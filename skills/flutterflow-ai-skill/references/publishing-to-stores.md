# Publishing to the App Store and Google Play

FlutterFlow can build the app and send it to both stores. The user does the steps with money, agreements, keys and the final submit. An agent prepares and checks.

How this page was checked: from the official pages of Apple, Google and FlutterFlow, read on 2026-12-24. **We did not publish an app with this skill.** Store rules change often, so open the linked page before you rely on a date or a number.

## Start these early

| What | Why it takes time |
|---|---|
| Apple Developer Program | A yearly paid membership, and Apple checks who you are ([enroll](https://developer.apple.com/programs/enroll/)) |
| Google Play developer account | US$25 once, and Google checks who you are ([docs](https://support.google.com/googleplay/android-developer/answer/6112435)) |
| Google's test for new personal accounts | For personal accounts made after 2023-11-13: a closed test with **at least 12 testers for 14 days in a row**, before you may ask for the public release ([docs](https://support.google.com/googleplay/android-developer/answer/14151465)) |
| Package name | It cannot be changed after the first release. Choose it well. |

## Before the first build

- [ ] The checks in [before you release](before-you-release.md) are done. They look for forgotten keys and test data.
- [ ] The app works on a **real phone**, not only in the browser. Try it without internet too.
- [ ] No test text, empty pages or buttons that do nothing. Apple rejects unfinished apps.
- [ ] The launcher icon has no transparent parts. Both stores refuse them, says FlutterFlow.
- [ ] **If people can create an account, they can also delete it in the app.** Both stores ask for this, and Google also wants a web page for it ([Apple](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion), [Google](https://support.google.com/googleplay/android-developer/answer/13327111)). Switching the account off is not enough. See [deleting an account](sign-in-and-private-data.md#deleting-an-account).
- [ ] If you offer sign-in with Google, Facebook or a similar service, Apple wants a second one that protects privacy, such as Sign in with Apple. There are exceptions ([rule 4.8](https://developer.apple.com/app-store/review/guidelines/#login-services)).
- [ ] Digital things sold in the app (premium features, subscriptions, coins) generally use the store's own payment system. There are exceptions, and they differ between countries ([Apple 3.1.1](https://developer.apple.com/app-store/review/guidelines/#in-app-purchase), [Google](https://support.google.com/googleplay/android-developer/answer/9858738)).
- [ ] A privacy policy is online, and its link works.
- [ ] Database rules are on and tested as a second user. See [sign-in and private data](sign-in-and-private-data.md) or [Supabase](supabase.md).
- [ ] Test keys are replaced by live keys. The user does this.

## Current technical limits

- **Google:** new apps and updates must target Android 16 (API level 36) since 2026-08-31 ([docs](https://developer.android.com/google/play/requirements/target-sdk)). The export of our test project already had `targetSdkVersion 36`. Yours is in `generated_code/android/app/build.gradle`.
- **Apple:** uploads must be built with Xcode 26 or newer ([docs](https://developer.apple.com/support/upcoming-requirements/)). When FlutterFlow builds the app, it uses its own computers. When you build it yourself, check your version.

## App Store

All of this is in the [FlutterFlow guide](https://docs.flutterflow.io/deployment/apple-app-store-deployment).

1. Make a *Bundle ID* in the Apple developer account. It is the same as the package name in FlutterFlow. Switch on the abilities the app uses, such as push notifications.
2. Make the app in App Store Connect.
3. In FlutterFlow open **Settings & Integrations > App Settings > Mobile Deployment > App Store**. Enter the App ID, the private key, the key ID and the issuer ID. **The user does this.** The key file never goes into the chat, a script or Git.
4. Click **Deploy To App Store**. A new deploy stops one that is still running.
5. The build arrives in App Store Connect. Test it with **TestFlight** first: up to 100 people of your team, or up to 10,000 others after a short review ([docs](https://developer.apple.com/testflight/)).
6. Fill in the texts, pictures and privacy answers. Give the reviewer a **test account that works** if the app has a sign-in. The user clicks **Add for Review**.

## Google Play

All of this is in the [FlutterFlow guide](https://docs.flutterflow.io/deployment/google-playstore-deployment).

1. Make the app in the Play Console and finish the tasks under **Set up your app**. The **Data safety** form is required, also for apps that collect nothing ([docs](https://support.google.com/googleplay/android-developer/answer/10787469)). Count what your packages and services collect too.
2. Make a *service account*, a user for programs, and upload its key file in FlutterFlow under **Mobile Deployment**. **The user does this.** Keep the file private.
3. **The first time only:** set the track to **Internal**, deploy, download the `.aab` file from FlutterFlow and upload it by hand to **Internal testing**.
4. After that, FlutterFlow can send new builds itself.
5. Go from internal testing to closed testing to production.

FlutterFlow signs the app with its own *upload key*. If the app was published before with another key, turn on **Upload Keystore** and use the old one.

## Common messages

| Message | Usual reason |
|---|---|
| `Only releases with status draft may be created on draft app` | The app was never released. Turn on **Submit as draft** in FlutterFlow, then roll it out in the Play Console. |
| `Changes cannot be sent for review automatically` | Turn on **Changes not sent for review** and deploy again. |
| Icon *can't be transparent nor contain an alpha channel* | Upload an icon without transparent parts. |
| `ITMS-91053: Missing API declaration` | A package uses something Apple wants a reason for. Update the package, or fill in **Privacy Manifest Configuration** in FlutterFlow. |
| A refusal at signing or with the key | Look in the Apple account first: is the membership paid, and is there a new agreement to accept? Do not make a new key just to try. |

## What an agent may do

It may read the project, go through the checklist, write drafts for the store texts and explain a message. It asks before every deploy. It does not pay, accept agreements, enter keys, submit for review or answer the privacy questions for the user. The user is responsible for those answers.
