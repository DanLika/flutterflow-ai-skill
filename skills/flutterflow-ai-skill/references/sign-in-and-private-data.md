# Sign-in and private data

Before you change a project with anything on this page, follow [Safe changes](safe-changes.md): dry run, ask the user, know the way back, read the result back.

Contents
- What the user sets up
- Pages for sign-in and a private list
- Close the page and the open rule
- The rule that protects the data
- The order for a new app

This page is for an app where people sign in with Firebase and see only their own data. On 2026-12-23 we pushed the scripts to a live test project with SDK 0.0.41+1 and used the app in Chrome with two made-up users. The rule passed 11 checks on the live database. A real phone and other sign-in methods are not tested.

## What the user sets up

- Firebase, connected in the FlutterFlow settings. The free Spark plan is enough to start.
- **Email/Password**, turned on under Authentication in the Firebase console.
- An index: a list that filters by one field and sorts by another needs one. The dry run does not check this. Without the index the running app shows no error, only the loading text that never ends. A new index took several minutes to get ready in our test, and until then the list looks the same. Deploy the indexes from FlutterFlow's Firestore settings, or open the link that Firebase prints in the app's log.

## Pages for sign-in and a private list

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
    body: Column(spacing: 12, children: [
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
        onTap: LoginEmailPassword(
          WidgetState('EmailField', WidgetStateProperty.text),
          WidgetState('PasswordField', WidgetStateProperty.text),
        ),
      ),
      Button(
        'Create account',
        name: 'SignUpButton',
        onTap: SignupEmailPassword(
          WidgetState('EmailField', WidgetStateProperty.text),
          WidgetState('PasswordField', WidgetStateProperty.text),
          confirmPassword: WidgetState('PasswordField', WidgetStateProperty.text),
        ),
      ),
    ]),
  ),
);

final myBooks = app.page(
  'MyBooksPage',
  route: '/my-books',
  isInitial: true,
  body: Scaffold(
    body: Column(children: [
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
        onTap: FirestoreCreate(books, fields: {
          'title': 'New book',
          'owner': const AuthUser(AuthUserField.userId),
          'created': Global(GlobalProperty.currentTimestamp),
        }),
      ),
      Button('Sign out', name: 'SignOutButton', onTap: const Logout()),
    ]),
  ),
);

app.firebaseAuth(
  providers: [FirebaseAuthProvider.email],
  homePage: myBooks,
  signInPage: signIn,
);
```

- Every document stores the user ID of its owner. The query asks only for documents of the signed-in user.
- `loading:` and `empty:` must be components, not plain widgets.
- The buttons read the text straight from the fields. Do not use `onChanged: SetState(...)` for this. It waits 2 seconds after the last key, so a quick tap would send an old or empty password.
- `obscureText: true` hides the password while the user types.
- To give each person their own document, add `autoCreateUserDocument: true` and `userCollectionName: 'users'` to `app.firebaseAuth`. In that collection `photo_url` must have the type `imagePath`, not `string`.

## Close the page and the open rule

Do this in a second script, after the push that adds the pages. Without it, two things are wrong (seen on a live project, 2026-12-23):

- A signed-out person can open `/my-books` by its address. They see no books, only "Loading..." that never ends.
- FlutterFlow makes its own rules for the new collection, and they let **everyone** read, change and delete the books. If somebody presses Deploy in the FlutterFlow Firestore settings, these can replace the safe rule below.

Add this import to the script:

```text
import 'package:flutterflow_ai/src/helpers/routing_helpers.dart'
    show setPageRequiresAuth;
```

```dart
app.raw((project) {
  setPageRequiresAuth(project, pageName: 'MyBooksPage', requiresAuth: true);
  final id = project.backend.collections.entries
      .singleWhere((e) => e.value.identifier.name == 'books')
      .key;
  final rules = project.backend.ensureFirestore().ensureRules().collectionRules;
  rules[id] = (rules[id]?.deepCopy() ?? CollectionRules())..isExcluded = true;
});
```

- `isExcluded` is the setting **exclude from rule generation** in the editor. From then on you keep the rule for this collection yourself.
- The dry run lists only the page. It does not mention the rule setting, so tell the user about it.
- After the push, look at `generated_code/firebase/firestore.rules`. There must be no `match /books` with `if true` in it. We have not tested what the Deploy button does after this.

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

- Rules do not filter a list. If the query does not ask for the user's own documents only, Firebase refuses the whole query.
- Read [how rules are deployed](state-actions-and-data.md#firebase-firestore) first. A deploy from the wrong place can remove other rules.
- Test signed out, and as a second user who must not see the first user's books.

## The order for a new app

1. First push the pages without sign-in and without Firestore.
2. The user sets up Firebase in FlutterFlow.
3. Add sign-in and Firestore with a second script.
4. Close the page and the open rule with a third script.
5. Deploy the rule and the index, wait until the index is ready, then test with two made-up users.

Until step 2 is done, the check stops with `... but Firebase config files are not uploaded`. The workspace sample `references/auth_shell_dsl.dart` hides this message with a filter called `_keepValidationError`. You may use that filter for a dry run, to check the rest of the script. Never use it for a push. A check that passes with it does not mean that Firebase is ready, so say this to the user.
