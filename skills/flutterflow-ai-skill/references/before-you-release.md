# Before you release

A last check before other people get the app. The first part is for an agent: it searches the exported code and changes nothing in the project. The second part needs a person with a phone. At the end there is a short report.

The rules of the stores are in [publishing to the stores](publishing-to-stores.md). Building the app is in [run the app on your own computer](run-on-your-computer.md).

How this page was checked: on 2026-12-24 the search commands ran on a Mac, on the code of our test app and on made-up keys. The commands were not run on Linux or Windows, and no app was sent to a store. The steps for a person come from the documentation.

## Get ready

1. Look at the top left corner of the FlutterFlow editor. If the project has more than one *environment*, the selected one decides which Firebase project and which values go into the export and into the released app ([docs](https://docs.flutterflow.io/testing/dev-environments)). It must be the real one, usually **Production**.
2. Get a new export: `flutterflow ai refresh-context <project-id>`. It changes only the files on your computer. An old export gives old answers.
3. Go into the folder: `cd generated_code`. `ls pubspec.yaml lib` must show both. In the wrong folder, a search finds nothing and looks like good news.

The commands are for the terminal on a Mac or Linux. On Windows, use Git Bash. They only read. **A result is a place to look at, not yet a mistake.** Fix mistakes in the project, not in `generated_code`.

## Part 1: the agent

### Keys first

Do this search first, because a file with a key in it must not be opened in a chat. `-l` makes the search print **file names only**. Do not remove it, and do not use `cat` on a file from this list.

```bash
find_key() { echo "== $1"; command grep -rlIE -e "$2" . ; }
find_key "Stripe, secret"   '(sk|rk)_(live|test)_[A-Za-z0-9]{8}|whsec_[A-Za-z0-9]{8}'
find_key "Supabase, secret" 'sb_secret_[A-Za-z0-9]{8}'
find_key "Private key"      'BEGIN [A-Z ]*PRIVATE KEY'
find_key "AI, GitHub, AWS"  'sk-[A-Za-z0-9_-]{20}|gh[pousr]_[A-Za-z0-9]{20}|github_pat_|AKIA[A-Z0-9]{16}'
find_key "Bearer token"     'Bearer [A-Za-z0-9._-]{16}'
find_key "Long token"       'eyJ[A-Za-z0-9_-]{10,}\.eyJ'
find_key "Google key"       'AIza[A-Za-z0-9_-]{30}'
echo "== Key in an address"
command grep -rlIiE "[?&][a-z_]*(key|token|appid|secret)=[A-Za-z0-9_-]{16}|api\.telegram\.org/bot[0-9]" .
echo "== Other"
command grep -rlIiE "(key|secret|token|password|authorization)['\"]? *[:=] *['\"][^'\"]{16,}['\"]" .
command grep -rlIE "(sk|hf|gsk|xai|SG|GOCSPX)[-_.][A-Za-z0-9_-]{16}|xox[abprs]-" .
echo "== Addresses with a name or password inside"
command grep -rlIE "[a-z]+://[^/\"' ]+@" .
find . -name "*.p8" -o -name "*.p12" -o -name "*.jks" -o -name "key.properties" -o -name ".env*"
```

| Result | Meaning |
|---|---|
| Google key in `firebase_config.dart`, `google-services.json` and `GoogleService-Info.plist` | Normal with Firebase. This key may be in the app if it is limited to Firebase services. The database rules protect the data ([docs](https://firebase.google.com/docs/projects/api-keys)). `firebase_config.dart` then also appears under "Other". |
| Google key in another file | Often for maps. The user checks in the Google Cloud console that it is [restricted](https://docs.flutterflow.io/best-practices/secure-api-keys). |
| Long token | Supabase's old *anon* key looks like this and may be in the app. The old `service_role` key looks the same and may **not**. The user opens **API Keys** in the Supabase dashboard and looks which of the two it is. |
| A secret key only in `firebase/functions/` | This code runs on a server and is not in the app. Keep the folder private. See [API keys](state-actions-and-data.md#api-keys). |
| A secret key in `lib`, `assets`, `web`, `ios` or `android` | **Stop the release.** Everybody who has the app can read it. |

If a secret key was already in a released app, in public or in a chat, taking it out is not enough. The user makes a new one at the service and switches the old one off.

**The "Other" search also lists harmless files.** In our test app these were FlutterFlow's own files, such as `nav.dart`. The user or the agent looks at the *names* in such a file, never at the values.

`command grep` means the normal search program. In some agent tools, plain `grep` skips the files named in `.gitignore`, and a key could be there.

No search knows every kind of key. These also miss a key that stands on the line after its name, and short passwords. Ask the user which services the app uses, and check where each key is.

### Pages

```bash
echo "== All pages and their addresses"
command grep -rhoE "static String route(Name|Path) = '[^']*'" lib

echo "== The page that opens first"
command grep -A 5 "name: '_initialize'" lib/flutter_flow/nav/nav.dart

echo "== For each page, the files that mention it"
command grep -rl "static String routeName" lib | sort | while read -r f; do
  page=$(command grep -oE "class [A-Za-z0-9_]+Widget " "$f" | head -1 | cut -d' ' -f2)
  from=$(command grep -rlw "$page" lib | command grep -vE "^${f%_widget.dart}_|^lib/index.dart|/nav/nav.dart" | tr '\n' ' ')
  echo "$page <- ${from:-NOTHING}"
done
```

- **Test pages:** read the list of names. Ask about each page that sounds like a trial, such as `HelloPage` or `BooksPageCopy`.
- **First page:** with sign-in there are two, one for signed-in people and one for everybody else. Both must be right.
- **`NOTHING`** is normal for the page that opens first. For any other page, ask the user. Two forgotten pages can also mention each other, so follow the way from the first page.
- **A page without a button to it is still in the app.** On the web, and through a [deep link](https://docs.flutterflow.io/concepts/navigation/deep-dynamic-linking) on a phone, its address can open it. Delete a test page. Do not only hide its button. Ask first, and see [safe changes](safe-changes.md).

### Test text and test buttons

```bash
command grep -rnowiE "test|temp|todo|debug|dummy|sample|lorem|asdf|xxx" lib --include='*_widget.dart'
command grep -rnE " pressed \.\.\.'" lib | cut -d: -f1,2
```

- The first search prints only the word it found, with the file and the line. No result is good. A normal sentence can contain "test" too. Read the line, unless the file was in the key list.
- The second one finds buttons without an action. FlutterFlow writes `<name of the widget> pressed ...` into their code.
- For each test button that you find, look whether it is inside an `if (...)`. Without a condition, everybody sees it.

### Example data

```bash
command grep -nE "^  [A-Za-z0-9_<>?, ]+ _[A-Za-z0-9]+ =" lib/app_state.dart | cut -d= -f1
```

These are the values that the app keeps. In FlutterFlow, look at their start values under **App State**. An empty list, `false`, `0` and `''` are harmless. A name, an email or a made-up book is not.

Also ask whether the project still runs on FlutterFlow's **sample data**. It can work in a published website and in an APK too ([docs](https://docs.flutterflow.io/testing/run-your-app)), so an app that shows data is no proof that the real database is connected. The user looks for made-up entries in the database.

### Servers

```bash
command grep -rhIE "https?://" lib assets | command grep -vE "://[^/\"' ]+@" | command grep -oE "https?://[A-Za-z0-9.-]+" | sort | uniq -c
command grep -rnoIiE "localhost|127\.0\.0\.1|10\.0\.2\.2|192\.168\.|ngrok|staging|sandbox|use[A-Za-z]*Emulator" lib assets

echo "== Firebase project"
command grep -oE '"project_id": *"[^"]*"' android/app/google-services.json
command grep -A 1 "PROJECT_ID" ios/Runner/GoogleService-Info.plist
command grep -oE 'projectId: *"[^"]*"' lib/backend/firebase/firebase_config.dart
```

- The first search prints only the name of each server. It leaves out lines with a name or password in the address, because it would print them. Those files are in the list from the key search. `github.com`, `stackoverflow.com` and `firebase.google.com` are usually links in comments. The user should know every other name.
- The second one should find nothing. `localhost` and `10.0.2.2` mean "this computer". They do not work on somebody else's phone.
- An address that starts with `http://` is not encrypted. Ask for `https://`.
- All three project names should be the project with the real data. `No such file` is normal without Firebase.

### Payments

```bash
command grep -rlIE "(pk|sk|rk)_test_[A-Za-z0-9]{8}" .
command grep -rlIE "['\"]test_[A-Za-z0-9]{8,}['\"]" lib assets
```

- The first one finds test keys of Stripe. They can stay in the settings next to the live keys. The user looks whether **Is Production** is on in FlutterFlow's Stripe settings ([docs](https://docs.flutterflow.io/integrations/payments/stripe)).
- The second one looks for a key of RevenueCat's Test Store. Such a key usually starts with `test_`. **With this key, a release build closes itself on purpose**, also in TestFlight ([docs](https://www.revenuecat.com/docs/test-and-launch/sandbox/test-store)). A debug build works, so you would not notice.
- No file is normal for an app without payments. More: [payments](payments.md).

### Messages in the log

```bash
command grep -rnoE "\b(print|debugPrint|log)\(" lib | cut -d: -f1 | sort | uniq -c
```

`print` and `debugPrint` write to the phone's log, [also in the release version](https://api.flutter.dev/flutter/foundation/debugPrint.html). FlutterFlow has some of its own for errors, in `app_state.dart`, `backend.dart`, `firebase_auth_manager.dart` and the folder `flutter_flow`. They are also in the export of our small test app. Look at the others, mostly in `lib/custom_code` and `custom_functions.dart`. An email, a token, a whole user or a whole answer from a server must not be there.

### Permissions, name and version

```bash
command grep -A 1 "UsageDescription" ios/Runner/Info.plist
command grep -ohE "android\.permission\.[A-Z_]+" android/app/src/main/AndroidManifest.xml
grep "^version:" pubspec.yaml
grep "applicationId " android/app/build.gradle
command grep -A 1 "CFBundleDisplayName" ios/Runner/Info.plist
```

- **Permission texts:** no result is normal for an app that uses no camera, photos, microphone or location. If it does, there must be a clear sentence for each one. Without it the access fails on an iPhone, and the app can crash ([Apple](https://developer.apple.com/documentation/uikit/requesting-access-to-protected-resources)). Write the texts in FlutterFlow, under **Permissions**. `android.permission.INTERNET` is normal.
- **Version:** `1.4.0+12` means version 1.4.0, build 12. FlutterFlow raises the build number when it sends the app to a store ([docs](https://docs.flutterflow.io/deployment/google-playstore-deployment)). If you build it yourself, the number must be higher than every one you uploaded before ([Android](https://developer.android.com/studio/publish/versioning)).
- **Name and package name:** `com.mycompany` or "My Project" means that nobody has chosen them yet. Do it before the first release.

If the app has a database, also check its rules: [sign-in and private data](sign-in-and-private-data.md) or [Supabase](supabase.md).

## A debug run is not proof

`flutter run` makes a *debug build*. The stores get a *release build*, and it can behave differently: it leaves out some checks, and some packages act differently in it, as RevenueCat does above. A part of a page that fails shows a red error in debug, but [only a gray area](https://docs.flutter.dev/testing/errors) in release.

So use the release build on a **real phone** before you send it. Simulators and emulators [cannot run one](https://docs.flutter.dev/testing/build-modes) for a phone. The commands, and a warning about an app that is already on the phone, are in [run the app on your own computer](run-on-your-computer.md). The builds in TestFlight and in Google's internal testing are release builds too.

## Part 2: the person

Use a made-up account, never a customer's.

- [ ] **New install.** Remove the app, install it, open it. Do the most important thing from start to end. Say no to every permission once: the app must still work.
- [ ] **Update.** Install the version that is in the store, sign in and save something. Then install the new one **over** it, with TestFlight or Google's internal testing. Are you still signed in, and is everything there? Skip this for a first release.
- [ ] **No internet.** Turn on airplane mode, open the app, and save something. You should see a clear message, not an endless circle.
- [ ] **Large text.** Choose a very large text size in the phone's settings. Can you still read and press everything? See [layout that fits](layout-that-fits.md).
- [ ] **Sign-out.** Sign out, press Back, and close and open the app. No private page may appear. Sign in as a second user: nothing from the first one may be there.
- [ ] **Account deletion.** Delete the made-up account in the app. Try to sign in again. Then look in the database and in the file storage: what is left?

## The report

The agent fills in part 1, and part 2 only with what the person said. **"Not checked" is a good answer. A guess is not.** Never write a key into the report, only the file name.

```text
Release check: <app>, version <number>, export from <date and time>
Environment / Firebase project: <name>

OK            First page: BooksPage
PROBLEM       Test page HelloPage is still in the app. Delete it?
PROBLEM       Secret key (Stripe) in lib/backend/<file>. Value not shown.
NOT CHECKED   Update over the old version: no phone here

Release build used on a real phone: yes / no, which phone
To decide by the user: <short list>
```

One open problem with a key, a payment, private data or a crash means: do not release yet. After a fix, make a new export and repeat the searches. The agent does not release the app by itself.
