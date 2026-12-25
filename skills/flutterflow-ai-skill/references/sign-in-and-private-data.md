# Sign-in and private data

Before you change a project with anything on this page, follow [Safe changes](safe-changes.md): dry run, ask the user, know the way back, read the result back.

Contents
- What the user sets up
- Pages for sign-in and a private list
- Close the page and the open rule
- The rule that protects the data
- The order for a new app

This page is for an app where people sign in with Firebase and see only their own data. On 2026-12-23 we pushed the scripts to a live test project with SDK 0.0.41+1 and used the app in Chrome with two made-up users. The rule passed 12 checks on the live database. A real phone and other sign-in methods are not tested.

## What the user sets up

- Firebase, connected in FlutterFlow under **Settings & Integrations > Project Setup > Firebase**. For a new Firebase project, choose **+ Create Project** and sign in with Google. Then generate the config files on the same page. Without them the check keeps failing ([docs](https://docs.flutterflow.io/integrations/firebase/connect-to-firebase)). The free Spark plan is enough to start.
- A Firestore database. For a Firebase project that you already had, create it in the Firebase console under **Firestore Database**. Choose production mode. Test mode lets everyone read and write for the first weeks.
- An older guide may tell you to invite a FlutterFlow e-mail address to your Firebase project. Do not follow it. FlutterFlow has turned that way off. If an older project still uses it, deploys fail until you choose **Reconnect Firebase Project** in the same Firebase settings.
- **Email/Password**, turned on under Authentication in the Firebase console.
- An index: a list that filters by one field and sorts by another needs one. The dry run does not check this. Without the index the running app shows no error, only the loading text that never ends. A new index took several minutes to get ready in our test, and until then the list looks the same. To deploy only the indexes, open **Firestore > Settings** in FlutterFlow, scroll to **Firestore Indexes** and press **Deploy** in that section. This deploy starts at once, without a page to review. The Firestore rules and **Delete User References** have **Deploy** buttons of their own. Do not press those. Or open the link that Firebase prints in the app's log.

## Pages for sign-in and a private list

**This example is for an app that has no sign-in yet.** If the project already has sign-in, leave out `SignInPage`, `isInitial: true` and the whole `app.firebaseAuth(...)` call. That call replaces the sign-in methods, the home page and the sign-in page that are already set. In our test it removed email sign-in, and the dry run still said `No changes detected` (2026-12-23).

```dart
final books = app.collection(
  'books',
  fields: {'title': string, 'owner': string, 'created': dateTime},
  description: 'Books, each owned by one user.',
);
final loading = app.component('BooksLoading', body: Text('Loading...'));
final empty = app.component('BooksEmpty', body: Text('No books yet'));

final signIn = app.page(
  'SignInPage',
  route: '/sign-in',
  body: Scaffold(
    body: Container(
      padding: 16,
      child: Column(
        spacing: 12,
        children: [
          TextField(
            name: 'EmailField',
            label: 'Email',
            keyboard: Keyboard.email,
          ),
          TextField(
            name: 'PasswordField',
            label: 'Password',
            obscureText: true,
          ),
          Button(
            'Sign in',
            name: 'SignInButton',
            width: double.infinity,
            height: 48,
            onTap: LoginEmailPassword(
              WidgetState('EmailField', WidgetStateProperty.text),
              WidgetState('PasswordField', WidgetStateProperty.text),
            ),
          ),
          Button(
            'Create account',
            name: 'SignUpButton',
            width: double.infinity,
            height: 48,
            onTap: SignupEmailPassword(
              WidgetState('EmailField', WidgetStateProperty.text),
              WidgetState('PasswordField', WidgetStateProperty.text),
              confirmPassword: WidgetState('PasswordField', WidgetStateProperty.text),
            ),
          ),
        ],
      ),
    ),
  ),
);

final myBooks = app.page(
  'MyBooksPage',
  route: '/my-books',
  isInitial: true,
  body: Scaffold(
    body: Container(
      padding: 16,
      child: Column(
        spacing: 12,
        children: [
          Expanded(
            ListView(
              query: FirestoreQuery(
                books,
                where: {'owner': const AuthUser(AuthUserField.userId)},
                orderBy: FirestoreOrderBy('created', descending: true),
                limit: 20,
              ),
              loading: loading(),
              empty: empty(),
              itemBuilder: (book) => Text(book['title']),
            ),
          ),
          Button(
            'Add a book',
            name: 'AddButton',
            width: double.infinity,
            height: 48,
            onTap: FirestoreCreate(books, fields: {
              'title': 'New book',
              'owner': const AuthUser(AuthUserField.userId),
              'created': Global(GlobalProperty.currentTimestamp),
            }),
          ),
          Button(
            'Sign out',
            name: 'SignOutButton',
            width: double.infinity,
            height: 48,
            onTap: const Logout(),
          ),
        ],
      ),
    ),
  ),
);

app.firebaseAuth(
  providers: [FirebaseAuthProvider.email],
  homePage: myBooks,
  signInPage: signIn,
);
```

The list listens for changes while it is on the screen, and Firebase counts every changed document that it receives as a read. To load it only once, add `singleTimeQuery: true` to `FirestoreQuery(...)`. Then a new row does not appear by itself.

- Every document stores the user ID of its owner. The query asks only for documents of the signed-in user.
- `limit: 20` hides older books without a word. Choose a number that fits, and tell the user.
- **This Add button is only the shortest example.** It says nothing when the save fails. Without internet, Firebase keeps the new book on the phone and sends it later. For a page where people write something of their own, with messages, use [private notes](private-notes.md).
- `loading:` and `empty:` must be components, not plain widgets.
- The buttons read the text straight from the fields. Do not use `onChanged: SetState(...)` for this. It waits 2 seconds after the last key, so a quick tap would send an old or empty password.
- `obscureText: true` hides the password while the user types.
- To give each person their own document, add `autoCreateUserDocument: true` and `userCollectionName: 'users'` to `app.firebaseAuth`. In that collection `photo_url` must have the type `imagePath`, not `string`. This collection is private too. Add it to the script in the [next section](#close-the-page-and-the-open-rule), and give it a block in [the rules](#the-rule-that-protects-the-data).

## Close the page and the open rule

**Put this in the same script that makes the collection and the pages, at the end.** Then there is no time in which the data is open. On 2026-12-25 we pushed a script like that, and the exported rules never had an open block for the new collection. If the pages are already in the project, use a separate script. Without this part, two things are wrong (seen on a live project, 2026-12-23):

- A signed-out person can open `/my-books` by its address. They see no books, only "Loading..." that never ends.
- FlutterFlow makes its own rules for the new collection, and they let **everyone** read, change and delete the books. If somebody presses Deploy for the Firestore **rules** in FlutterFlow, these can replace the safe rule below.

Add this import to the script:

```text
import 'package:flutterflow_ai/src/helpers/routing_helpers.dart'
    show setPageRequiresAuth;
```

```dart
app.raw((project) {
  setPageRequiresAuth(project, pageName: 'MyBooksPage', requiresAuth: true);
  final rules = project.backend.ensureFirestore().ensureRules().collectionRules;
  for (final name in ['books']) {
    final id = project.backend.collections.entries
        .singleWhere((e) => e.value.identifier.name == name)
        .key;
    rules[id] = (rules[id]?.deepCopy() ?? CollectionRules())..isExcluded = true;
  }
});
```

- Name only collections that exist in FlutterFlow. The script stops at any other name.
- The list must name every private collection. If you use the `users` collection, write `['books', 'users']`. User documents often hold e-mail addresses.
- `isExcluded` is the **Exclude** option in the FlutterFlow Firestore rules. From then on you keep the rule for this collection yourself.
- The dry run can leave out a new collection, and it does not mention the rule setting. Tell the user about both.
- After the push, look at `generated_code/firebase/firestore.rules`. There must be no `match /books` with `if true` in it, and no such block for `users`. The editor can still say `Firestore rules not deployed`, also when your own rule is live. That message is about FlutterFlow's own deploys. In our test (2026-12-24), pressing **Deploy** for the rules with `books` excluded kept the live `books` block, and all 12 access checks still passed. Publish your own rule first. In the Deploy dialog, open **After** and check that your block is there before you press **Deploy Now**. If it is missing, press **Cancel**.

## The rule that protects the data

The query in the app is not protection. Anyone can send their own request, so the rule has to refuse it:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function signedIn() { return request.auth != null; }
    match /books/{id} {
      allow create: if signedIn() && request.resource.data.owner == request.auth.uid;
      allow read, delete: if signedIn() && resource.data.owner == request.auth.uid;
      allow update: if signedIn() && resource.data.owner == request.auth.uid
                    && request.resource.data.owner == request.auth.uid;
    }
  }
}
```

- The file must have a block for every collection that the app uses. Firebase refuses everything that no block allows. If you turned on `autoCreateUserDocument`, add a second block after the `books` block. Write its first line like the `books` one, with `users` instead of `books` and `{uid}` instead of `{id}`. This is the only line inside it:

  ```text
  allow read, create, update, delete: if signedIn() && request.auth.uid == uid;
  ```

  **Users can change every field in their own `users` document.** Never keep a role such as "admin", a balance or "has paid" there, because anyone could give it to themselves. Keep such values in a collection of their own, which only code on a server can change. The user may read it, and nobody can write to it from an app:

  ```text
  match /roles/{uid} {
    allow read: if signedIn() && request.auth.uid == uid;
    allow write: if false;
  }
  ```

  Add `roles` to the list of excluded collections too, if it is a collection in FlutterFlow.

- **How to publish it:** in the Firebase console, open **Firestore Database > Rules**. Save a copy of the rules that are there. Add your blocks, and keep the blocks of the other collections. Show the user the complete new rules and the Firebase project ID, and wait for a yes. Then the user presses **Publish**. This replaces the whole live file.
- **One open block opens everything it covers.** If the live rules have a block such as `match /{document=**}` with `if true` or a date in it, it also opens your private collection. Tell the user. Remove it only after a yes, and only when every collection has its own block.
- **Never run `firebase deploy` inside `generated_code/firebase`, and never run `flutterflow deploy-firebase`.** Both use FlutterFlow's rules file. Once `books` is excluded, the rules file there has no block for it, so the deploy would remove it and lock everyone out.
- **Who can still read the data?** With these rules, no other user of the app. The owner of the Firebase project, and everyone who has access to its console, can still read everything. Say this when the user asks if the data is really private.
- Rules do not filter a list. If the query does not ask for the user's own documents only, Firebase refuses the whole query.
- Read [how rules are deployed](state-actions-and-data.md#firebase-firestore) first. A deploy from the wrong place can remove other rules.
- Test signed out, and as a second user who must not see the first user's books.

## Deleting an account

`DeleteAccount()` removes only the sign-in. The books and the `users` document stay behind, and afterwards the user can no longer remove them. Delete the data first and the account last. A tested action and a page are in [deleting an account](deleting-an-account.md).

## The order for a new app

1. First push the pages without sign-in and without Firestore.
2. The user sets up Firebase in FlutterFlow.
3. Add sign-in and Firestore with a second script. The same script closes the page and the open rule.
4. After the user's yes, publish the rule in the Firebase console and deploy only the index, wait until the index is ready, then test with two made-up users.

Until step 2 is done, the check stops with `... but Firebase config files are not uploaded`. The workspace sample `references/auth_shell_dsl.dart` hides this message with a filter called `_keepValidationError`. You may use that filter for a dry run, to check the rest of the script. Never use it for a push. A check that passes with it does not mean that Firebase is ready, so say this to the user.
