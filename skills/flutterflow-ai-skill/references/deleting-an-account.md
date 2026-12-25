# Deleting an account

With this page you can add a **Delete my account** button. It asks first, removes the user's data, and deletes the account last. Both stores ask for such a button when people can make an account in the app ([Apple](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion), [Google](https://support.google.com/googleplay/android-developer/answer/13327111)).

It belongs to the example in [sign-in and private data](sign-in-and-private-data.md): sign-in with email and password, a `books` collection with a text field `owner`, and one document for each user in `users`.

How this page was checked (2026-12-24): the action ran in Chrome with a local copy of Firebase (the emulators), our rules and made-up users. With a wrong or empty password, and without a rule for `users`, nothing was deleted. With the right password the books, the `users` document and the account were gone, also with 852 books, and another user kept everything. On 2026-12-25 we also pushed the page to a test project and pressed the buttons in the exported app in Chrome, again with the emulators: cancel and a wrong password deleted nothing, and the right one deleted everything and opened the sign-in page. A wrong and the right password gave the same results on an iPhone simulator. Nothing was tested on a real phone or with a real Firebase project.

## Why the order matters

`DeleteAccount()` removes only the sign-in. The books and the `users` document stay. Afterwards the user is signed out, and the rules no longer let the app remove them. So:

1. Ask, and let the user type the password again. Firebase can refuse to delete an account after an old sign-in, and then the data would already be gone.
2. Delete the user's documents in every collection, and the document in `users`.
3. Delete the account last.

**Do not copy the Delete button from the workspace sample `references/auth_shell_dsl.dart`.** It has only `DeleteAccount()`: no question, and the data stays behind.

## Before you start

- The live rules must let users delete their own documents, in `books` and in `users`. See [the rules](sign-in-and-private-data.md#the-rule-that-protects-the-data). Without a block for `users`, the action below stops before it deletes anything.
- Make a list of everything the app keeps about a user. This example deletes only books and the `users` document. Add your other collections, uploaded photos, and data saved on the phone.
- This is for email and password. A user of Google or Apple has no password here and needs a new sign-in with that service. We have no example for that.

## The action

It answers `ok` only when the account is gone. Every other answer is a message for the user.

```dart
final deleteMyAccount = app.customAction(
  'deleteMyAccount',
  args: {'password': string},
  returns: string,
  description: 'Deletes the data of the user, then the account.',
  code: r'''
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<String> deleteMyAccount(String? password) async {
  const wait = Duration(seconds: 20);
  const size = 400;
  final user = FirebaseAuth.instance.currentUser;
  final email = user?.email;
  if (user == null || email == null) return 'Sign in first.';
  if (password == null || password.isEmpty) return 'Enter your password.';

  // 1. A new sign-in. Nothing is deleted before this works.
  try {
    await user
        .reauthenticateWithCredential(
            EmailAuthProvider.credential(email: email, password: password))
        .timeout(wait);
  } catch (_) {
    return 'We could not check your password. Nothing was deleted.';
  }

  // 2. The data. The last books and the users document go together.
  final db = FirebaseFirestore.instance;
  const fromServer = GetOptions(source: Source.server);
  final books = db.collection('books').where('owner', isEqualTo: user.uid);
  final profile = db.collection('users').doc(user.uid);
  var started = false;
  try {
    await profile.get(fromServer).timeout(wait);
    var more = true;
    while (more) {
      final found = await books.limit(size).get(fromServer).timeout(wait);
      more = found.docs.length == size;
      final batch = db.batch();
      for (final book in found.docs) {
        batch.delete(book.reference);
      }
      if (!more) batch.delete(profile);
      started = true;
      await batch.commit().timeout(wait);
    }
  } catch (_) {
    return started
        ? 'Your account was not deleted, but some of your data may be gone. '
            'Please try again.'
        : 'We could not reach your data. Nothing was deleted.';
  }

  // 3. The account, last.
  try {
    await user.delete().timeout(wait);
  } catch (_) {
    return 'Your data was deleted, but maybe not your account. '
        'Please try again.';
  }
  return 'ok';
}
''',
);
```

## The page

```dart
app.ensurePage(
  'AccountPage',
  route: '/account',
  state: {
    'busy': bool_.withDefault(false),
    'message': string.withDefault(''),
  },
  body: Scaffold(
    appBar: AppBar(title: 'Account'),
    body: Column(
      scrollable: true,
      padding: 16,
      spacing: 12,
      crossAxis: CrossAxis.start,
      children: [
        Text('This deletes your books, your profile and your account.'),
        TextField(
          name: 'AccountPasswordField',
          label: 'Password',
          obscureText: true,
        ),
        Text(
          State('message'),
          name: 'AccountMessageText',
          color: Colors.error,
          visible: Not(Equals(State('message'), '')),
        ),
        Button(
          'Delete my account',
          name: 'DeleteMyAccountButton',
          width: double.infinity,
          height: 48,
          disabled: Equals(State('busy'), true),
          onTap: ConfirmDialog(
            title: 'Delete your account?',
            message: 'You cannot get your books back.',
            confirmText: 'Delete',
            dismissText: 'Cancel',
            onConfirm: [
              SetState('busy', true),
              SetState('message', ''),
              CallCustomAction(
                deleteMyAccount,
                args: {
                  'password': WidgetState(
                    'AccountPasswordField',
                    WidgetStateProperty.text,
                  ),
                },
                outputAs: 'deleteResult',
              ),
              If(
                Not(Equals(ActionOutput('deleteResult'), 'ok')),
                then: [
                  SetState('message', ActionOutput('deleteResult')),
                  SetState('busy', false),
                ],
              ),
            ],
          ),
        ),
        Button(
          'Back',
          name: 'AccountBackButton',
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

app.raw((project) {
  setPageRequiresAuth(project, pageName: 'AccountPage', requiresAuth: true);
});
```

`setPageRequiresAuth` needs the import from [close the page](sign-in-and-private-data.md#close-the-page-and-the-open-rule). With it, the app should go to the sign-in page by itself when the account is gone. Add a button to this page from a page that users already have, for example the settings. The red message is hard to read on a light page. [This line](keyboard-and-forms.md#a-field-that-may-stay-empty-with-a-list-on-the-same-page) gives a darker red.

## What it cannot do

- Firestore deletes at most a few hundred documents in one step here. If the connection breaks with more than 400 books, some can already be gone. The account is still there, and the user can try again.
- For a lot of data, or many collections, let [code on a server](cloud-functions.md) do it.
- Google also wants a web page where people can ask for this without the app.

**Check:** make two made-up users with a few books each. Try a wrong password first: nothing may disappear. Then delete one user, and look in the Firebase console: their books, their `users` document and their account are gone, and the other user still has everything.
