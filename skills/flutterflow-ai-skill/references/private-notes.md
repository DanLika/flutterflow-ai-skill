# Private notes: add, open, change and delete in Firestore

With this page you can build a page where every signed-in person has their own list. They can add something, open it, change it and delete it, and they get a message when something fails. The example is notes with a title and a text.

How this page was checked (2026-12-25): the script was pushed to a test project, and the exported app was used in Chrome with a local copy of Firebase (the emulators) and two made-up users. We tried a missing title, a new note, a change, a save without internet, a delete, and the address of a note that was deleted or belongs to somebody else. The rule passed 29 checks there, such as a forged owner and a signed-out reader. Nothing was tested on a real phone or with a real Firebase project. The emulators do not ask for an index, so that part was not tested here.

## Before you start

- Sign-in must already work, with a page that opens for signed-out people. See [sign-in and private data](sign-in-and-private-data.md). Read its part about [publishing rules](sign-in-and-private-data.md#the-rule-that-protects-the-data) too.
- The user needs one more index: collection `notes`, `owner` ascending, `created` descending. That page also says how to deploy only the index.
- Does the app have a button that [deletes the account](deleting-an-account.md)? Then its action must delete the notes too.

The script needs one more import:

```text
import 'package:flutterflow_ai/src/helpers/routing_helpers.dart'
    show setPageRequiresAuth;
```

## The data and four actions

The normal Firestore actions also work without internet: they keep the change on the phone and send it later. The user gets no message when the server refuses it. These actions ask the server and give back `ok` or a message.

```dart
// Private notes: one document per note, each owned by one signed-in person.
final notes = app.collection(
  'notes',
  fields: {
    'title': string,
    'text': string,
    'owner': string,
    'created': dateTime,
  },
  description: 'Private notes, each owned by one user.',
);

// What opening a note gives back to the page.
final openedNote = app.struct('OpenedNote', {
  'noteId': string,
  'title': string,
  'text': string,
  'problem': string,
  'isNew': bool_,
});

// Asks the server for the same list as the page does. A live list shows no
// error by itself, so this gives the words for it.
final checkNotes = app.customAction(
  'checkNotes',
  returns: string,
  description: 'Empty when the notes can be loaded, else a message.',
  code: r'''
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<String> checkNotes() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return 'Please sign in first.';
  try {
    await FirebaseFirestore.instance
        .collection('notes')
        .where('owner', isEqualTo: uid)
        .orderBy('created', descending: true)
        .limit(1)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    return '';
  } on FirebaseException catch (e) {
    if (e.code == 'permission-denied' || e.code == 'failed-precondition') {
      return 'Your notes cannot be shown right now. Please try again later.';
    }
    return 'We could not load your notes. Check your internet and try again.';
  } catch (_) {
    return 'We could not load your notes. Check your internet and try again.';
  }
}
''',
);

// Without a reference it prepares a new note. The ID is chosen here, once,
// so a second tap on Save after a lost answer cannot make a second note.
final openNote = app.customAction(
  'openNote',
  args: {'noteRef': docRef(notes)},
  returns: openedNote,
  description: 'Loads one note, or prepares a new one.',
  code: r'''
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<OpenedNoteStruct> openNote(DocumentReference? noteRef) async {
  OpenedNoteStruct answer(String id, String title, String text, String problem) =>
      OpenedNoteStruct(
          noteId: id, title: title, text: text, problem: problem, isNew: false);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return answer('', '', '', 'Please sign in first.');
  final notes = FirebaseFirestore.instance.collection('notes');
  if (noteRef == null) {
    return OpenedNoteStruct(
        noteId: notes.doc().id, title: '', text: '', problem: '', isNew: true);
  }
  const gone = 'This note was deleted, or it is not yours.';
  try {
    final found = await notes
        .doc(noteRef.id)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    final data = found.data();
    if (data == null || data['owner'] != uid) return answer('', '', '', gone);
    return answer(noteRef.id, '${data['title'] ?? ''}', '${data['text'] ?? ''}', '');
  } on FirebaseException catch (e) {
    return answer(
        '',
        '',
        '',
        e.code == 'permission-denied'
            ? gone
            : 'We could not open the note. Check your internet and try again.');
  } catch (_) {
    return answer('', '', '',
        'We could not open the note. Check your internet and try again.');
  }
}
''',
);

// A transaction needs the server. Without internet it fails, and does not
// wait on the phone to be sent later.
final saveNote = app.customAction(
  'saveNote',
  args: {'noteId': string, 'isNew': bool_, 'title': string, 'text': string},
  returns: string,
  description: 'Adds or changes one note. Gives back ok or a message.',
  code: r'''
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<String> saveNote(
    String? noteId, bool? isNew, String? title, String? text) async {
  final cleanTitle = (title ?? '').trim();
  final cleanText = (text ?? '').trim();
  if (cleanTitle.isEmpty) return 'Enter a title.';
  if (cleanTitle.length > 100) return 'Use 100 letters or fewer in the title.';
  if (cleanText.isEmpty) return 'Write something in the note.';
  if (cleanText.length > 10000) {
    return 'Use 10000 letters or fewer in the note.';
  }
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return 'Please sign in first.';
  if (noteId == null || noteId.isEmpty) return 'Open the note again first.';
  final db = FirebaseFirestore.instance;
  final ref = db.collection('notes').doc(noteId);
  try {
    final saved = await db.runTransaction<bool>((tx) async {
      final now = await tx.get(ref);
      if (now.exists) {
        tx.update(ref, {'title': cleanTitle, 'text': cleanText});
        return true;
      }
      if (isNew != true) return false;
      tx.set(ref, {
        'title': cleanTitle,
        'text': cleanText,
        'owner': uid,
        'created': FieldValue.serverTimestamp(),
      });
      return true;
    }).timeout(const Duration(seconds: 20));
    return saved ? 'ok' : 'This note was already deleted.';
  } on FirebaseException catch (e) {
    if (e.code == 'permission-denied') {
      return 'You are not allowed to save this note.';
    }
    return 'We could not save the note. Check your internet and tap Save again.';
  } catch (_) {
    return 'We could not save the note. Check your internet and tap Save again.';
  }
}
''',
);

final deleteNote = app.customAction(
  'deleteNote',
  args: {'noteId': string},
  returns: string,
  description: 'Deletes one note. Gives back ok or a message.',
  code: r'''
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<String> deleteNote(String? noteId) async {
  if (FirebaseAuth.instance.currentUser == null) return 'Please sign in first.';
  if (noteId == null || noteId.isEmpty) return 'Open the note again first.';
  final db = FirebaseFirestore.instance;
  final ref = db.collection('notes').doc(noteId);
  try {
    await db.runTransaction<void>((tx) async {
      final now = await tx.get(ref);
      if (now.exists) tx.delete(ref);
    }).timeout(const Duration(seconds: 20));
    return 'ok';
  } on FirebaseException catch (e) {
    if (e.code == 'permission-denied') {
      return 'You are not allowed to delete this note.';
    }
    return 'We could not delete the note. Check your internet and try again.';
  } catch (_) {
    return 'We could not delete the note. Check your internet and try again.';
  }
}
''',
);
```

- **The ID of a new note is made when the page opens.** If the answer gets lost and the user taps **Save** again, the same note is saved, not a second one.
- **`FieldValue.serverTimestamp()` is the clock of the server.** A phone with a wrong clock cannot mix up the order.
- **`checkNotes` is there because a live list shows no error.** Without the index or with a wrong rule, the list only says "Loading..." for ever.

## The list

```dart
final loading = app.component('NotesLoading', body: Text('Loading...'));
final empty = app.component('NotesEmpty', body: Text('No notes yet'));

List<DslAction> check() => [
      SetState('problem', ''),
      CallCustomAction(checkNotes, outputAs: 'notesCheck'),
      SetState('problem', ActionOutput('notesCheck')),
    ];

app.ensurePage(
  'MyNotesPage',
  route: '/my-notes',
  state: {'problem': string.withDefault('')},
  onLoad: check(),
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      crossAxis: CrossAxis.start,
      children: [
        Text('My notes', name: 'MyNotesTitle', style: Styles.headlineMedium),
        Text(
          State('problem'),
          name: 'NotesProblemText',
          color: Colors.primaryText,
          visible: Not(Equals(State('problem'), '')),
        ),
        Button(
          'Try again',
          name: 'NotesTryAgainButton',
          width: double.infinity,
          height: 48,
          visible: Not(Equals(State('problem'), '')),
          onTap: [
            CallCustomAction(checkNotes, outputAs: 'notesCheckAgain'),
            SetState('problem', ActionOutput('notesCheckAgain')),
          ],
        ),
        Expanded(
          ListView(
            name: 'NotesList',
            spacing: 8,
            query: FirestoreQuery(
              notes,
              where: {'owner': const AuthUser(AuthUserField.userId)},
              orderBy: FirestoreOrderBy('created', descending: true),
              limit: 200,
            ),
            loading: loading(),
            empty: empty(),
            itemBuilder: (note) => Container(
              name: 'NoteRow',
              width: double.infinity,
              padding: 16,
              color: Colors.secondaryBackground,
              borderRadius: 12,
              onTap: Navigate(
                'NotePage',
                params: {'noteRef': DocumentReferenceOf(note)},
              ),
              child: Column(
                spacing: 4,
                crossAxis: CrossAxis.start,
                children: [
                  Text(note['title'], style: Styles.titleMedium, maxLines: 1),
                  Text(note['text'], maxLines: 2),
                ],
              ),
            ),
          ),
        ),
        Button(
          'New note',
          name: 'NewNoteButton',
          width: double.infinity,
          height: 48,
          onTap: Navigate('NotePage'),
        ),
        Button(
          'Back',
          name: 'NotesBackButton',
          variant: ButtonVariant.text,
          textColor: Colors.primaryText,
          width: double.infinity,
          height: 48,
          onTap: const NavigateBack(navigateToRootPageOnFailure: true),
        ),
      ],
    ),
  ),
);
```

`limit: 200` hides older notes without a word. Tell the user.

## One page to add, change and delete

```dart
List<DslAction> open(String output) => [
      CallCustomAction(
        openNote,
        args: {'noteRef': PageParam('noteRef')},
        outputAs: output,
      ),
      SetState('problem', ActionOutput(output)['problem']),
      If(
        Equals(ActionOutput(output)['problem'], ''),
        then: [
          SetFormField('NoteTitleField', ActionOutput(output)['title']),
          SetFormField('NoteTextField', ActionOutput(output)['text']),
          SetState('isNew', ActionOutput(output)['isNew']),
          SetState('noteId', ActionOutput(output)['noteId']),
        ],
      ),
    ];

final ready = Not(Equals(State('noteId'), ''));

app.ensurePage(
  'NotePage',
  route: '/note',
  params: {'noteRef': PageParameter(docRef(notes), optional: true)},
  state: {
    'noteId': string.withDefault(''),
    'isNew': bool_.withDefault(true),
    'problem': string.withDefault(''),
    'busy': bool_.withDefault(false),
  },
  onLoad: open('opened'),
  body: Scaffold(
    body: Column(
      children: [
        Expanded(
          Column(
            scrollable: true,
            padding: 16,
            spacing: 12,
            crossAxis: CrossAxis.start,
            children: [
              Text('Note', name: 'NoteHeading', style: Styles.headlineMedium),
              TextField(
                name: 'NoteTitleField',
                label: 'Title',
                maxLines: 1,
                visible: ready,
              ),
              TextField(
                name: 'NoteTextField',
                label: 'Text',
                maxLines: 8,
                visible: ready,
              ),
            ],
          ),
        ),
        Container(
          padding: 16,
          child: Column(
            spacing: 8,
            children: [
              Text(
                State('problem'),
                name: 'NoteProblemText',
                color: Colors.primaryText,
                visible: Not(Equals(State('problem'), '')),
              ),
              Button(
                'Open again',
                name: 'OpenNoteAgainButton',
                width: double.infinity,
                height: 48,
                visible: Equals(State('noteId'), ''),
                onTap: open('openedAgain'),
              ),
              Button(
                'Save',
                name: 'SaveNoteButton',
                width: double.infinity,
                height: 48,
                visible: ready,
                disabled: Equals(State('busy'), true),
                onTap: If(
                  Equals(State('busy'), false),
                  then: [
                    SetState('busy', true),
                    SetState('problem', ''),
                    CallCustomAction(
                      saveNote,
                      args: {
                        'noteId': State('noteId'),
                        'isNew': State('isNew'),
                        'title': WidgetState(
                          'NoteTitleField',
                          WidgetStateProperty.text,
                        ),
                        'text': WidgetState(
                          'NoteTextField',
                          WidgetStateProperty.text,
                        ),
                      },
                      outputAs: 'saveResult',
                    ),
                    If(
                      Equals(ActionOutput('saveResult'), 'ok'),
                      then: [
                        const NavigateBack(navigateToRootPageOnFailure: true),
                      ],
                      orElse: [
                        SetState('problem', ActionOutput('saveResult')),
                        SetState('busy', false),
                      ],
                    ),
                  ],
                ),
              ),
              Button(
                'Delete',
                name: 'DeleteNoteButton',
                width: double.infinity,
                height: 48,
                variant: ButtonVariant.outlined,
                textColor: Colors.primaryText,
                visible: Equals(State('isNew'), false),
                disabled: Equals(State('busy'), true),
                onTap: ConfirmDialog(
                  title: 'Delete this note?',
                  message: 'You cannot get it back.',
                  confirmText: 'Delete',
                  dismissText: 'Cancel',
                  onConfirm: [
                    SetState('busy', true),
                    SetState('problem', ''),
                    CallCustomAction(
                      deleteNote,
                      args: {'noteId': State('noteId')},
                      outputAs: 'deleteResult',
                    ),
                    If(
                      Equals(ActionOutput('deleteResult'), 'ok'),
                      then: [
                        const NavigateBack(navigateToRootPageOnFailure: true),
                      ],
                      orElse: [
                        SetState('problem', ActionOutput('deleteResult')),
                        SetState('busy', false),
                      ],
                    ),
                  ],
                ),
              ),
              Button(
                'Back',
                name: 'NoteBackButton',
                variant: ButtonVariant.text,
                textColor: Colors.primaryText,
                width: double.infinity,
                height: 48,
                onTap: const NavigateBack(navigateToRootPageOnFailure: true),
              ),
            ],
          ),
        ),
      ],
    ),
  ),
);
```

## Close both pages and the open rule

This belongs at the end of **the same script**. Then FlutterFlow never makes an open rule for the notes.

```dart
app.raw((project) {
  setPageRequiresAuth(project, pageName: 'MyNotesPage', requiresAuth: true);
  setPageRequiresAuth(project, pageName: 'NotePage', requiresAuth: true);
  final id = project.backend.collections.entries
      .singleWhere((e) => e.value.identifier.name == 'notes')
      .key;
  final rules = project.backend.ensureFirestore().ensureRules().collectionRules;
  rules[id] = (rules[id]?.deepCopy() ?? CollectionRules())..isExcluded = true;
});
```

After the push, look at `generated_code/firebase/firestore.rules`. There must be no `match /notes` in it. Then add a button that opens `MyNotesPage`, in a second script.

## The rule

Until the user publishes this block, Firebase refuses everything on these pages, unless another block is open. Add it to the live rules, and keep the blocks of the other collections.

```text
match /notes/{id} {
  function mine() {
    return request.auth != null && resource.data.owner == request.auth.uid;
  }
  function goodText() {
    let d = request.resource.data;
    return d.keys().hasOnly(['title', 'text', 'owner', 'created'])
           && d.title is string && d.title.size() > 0 && d.title.size() <= 100
           && d.text is string && d.text.size() > 0 && d.text.size() <= 10000;
  }
  // "resource == null" is a note that does not exist (new or deleted).
  allow get: if request.auth != null && (resource == null || mine());
  allow list: if mine();
  allow create: if request.auth != null
                && request.resource.data.owner == request.auth.uid
                && request.resource.data.created == request.time
                && goodText();
  allow update: if mine()
                && request.resource.data.diff(resource.data).affectedKeys()
                   .hasOnly(['title', 'text'])
                && goodText();
  allow delete: if mine();
}
```

- `resource == null` is a note that does not exist. Without this part, an old address of a deleted note looks like a refusal.
- A new note needs the ID of the signed-in user as its owner. After that, nobody can change the owner or the date, not even the owner.
- Nobody can add other fields. If you add a field to the notes later, add it to the lists in the rule too.
- **Look for a block such as `match /{document=**}` in the live rules.** It can open the notes to everyone, whatever this block says.
- The owner of the Firebase project can still read all notes in the console. Say so when the user asks if they are really private.

**Check:** make two made-up users. The second one must see an empty list, and must not open a note of the first one by its address. Then switch the internet off and tap **Save**: the message must come, and the typed text must stay.
