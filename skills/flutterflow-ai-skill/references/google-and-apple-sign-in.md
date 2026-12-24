# Sign-in with Google and Apple

Read [sign-in and private data](sign-in-and-private-data.md) first. It shows the sign-in page, the private list and the rules. This page only adds two buttons to it.

How this page was checked: the script passed a dry run on a test project that already had email sign-in, with SDK 0.0.41+1 (2026-12-24). **We did not push it, and nobody signed in with Google or Apple.** The steps outside the script come from the linked pages.

## What it costs

- Google sign-in needs no paid plan in Firebase for a normal small app ([prices](https://firebase.google.com/pricing)).
- Sign in with Apple needs the paid Apple Developer Program.
- **If your iPhone app offers Google sign-in, Apple wants a second sign-in that protects privacy,** such as Sign in with Apple. There are exceptions ([rule 4.8](https://developer.apple.com/app-store/review/guidelines/#login-services)).

## What the user sets up

**Google** ([docs](https://docs.flutterflow.io/integrations/authentication/firebase/google-oauth-login)):

1. In the Firebase console, under **Authentication > Sign-in method**, switch on **Google**.
2. For Android, add the *SHA-1 fingerprint* of the app in the Firebase project settings. It is a short code that says which app is asking. The key for testing and the key of Google Play have different codes, so add both. Then generate the config files in FlutterFlow again.
3. For a website, add its address under **Authentication > Settings > Authorized domains**.

**Apple** ([docs](https://docs.flutterflow.io/integrations/authentication/firebase/apple)):

1. In the Apple developer account, open the identifier of the app and switch on **Sign In with Apple**.
2. In the Firebase console, switch on **Apple** as a sign-in method.
3. Somebody can hide the real email address. Apple then gives the app another address that forwards the mail. To write to it, first register your sender address with Apple.

## The script

```dart
app.ensurePage(
  'SocialSignInPage',
  route: '/social-sign-in',
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      children: [
        Button(
          'Continue with Google',
          name: 'GoogleButton',
          width: double.infinity,
          height: 48,
          onTap: const LoginWithGoogle(),
        ),
        Button(
          'Continue with Apple',
          name: 'AppleButton',
          visible: Global(GlobalProperty.isIos),
          width: double.infinity,
          height: 48,
          onTap: const LoginWithApple(),
        ),
      ],
    ),
  ),
);

app.firebaseAuth(
  providers: [
    FirebaseAuthProvider.email,
    FirebaseAuthProvider.google,
    FirebaseAuthProvider.apple,
  ],
  homePage: ff.Pages.myBooksPage,
  signInPage: ff.Pages.signInPage,
);
```

- **`app.firebaseAuth(...)` replaces the settings that are there.** Write every sign-in method that must stay, also the old ones. A list without email switches email sign-in off, and the dry run does not warn you (from experience, not tested again).
- If the project makes a document for each user, also write `autoCreateUserDocument: true` and `userCollectionName` in the same call.
- Without the new methods in `providers`, the dry run stops with `LoginWithGoogle() requires auth provider GOOGLE`.
- The Apple button is visible only on an iPhone or iPad. FlutterFlow supports it only there, and it does not work in Run Mode. Everybody else needs another method.
- Put the buttons on your real sign-in page, as in [change an existing page](pages-and-components.md#change-an-existing-page). Google and Apple have rules for how their buttons look ([Google](https://developers.google.com/identity/branding-guidelines), [Apple](https://developer.apple.com/design/human-interface-guidelines/sign-in-with-apple)).

## Test it

1. Each method with a new account, then sign out and sign in again.
2. Close the Google or Apple window without choosing anything. The app must stay on the sign-in page.
3. The same email address with a password first and with Google later. **The old password may stop working,** because Firebase trusts Google more than an email address that nobody has confirmed ([docs](https://firebase.google.com/docs/auth/users)). Asking people to confirm their email address first helps.
4. On a real phone, with the version from the store or TestFlight. The fingerprint is often wrong only there.
5. The [private list](sign-in-and-private-data.md) with two accounts: neither may see the books of the other.
6. Deleting the account inside the app. Both stores ask for it. With Sign in with Apple, Apple also wants the app to cancel its access (*revoke the token*). Somebody with a subscription must hear that it goes on until they cancel it ([docs](https://developer.apple.com/support/offering-account-deletion-in-your-app/)).
