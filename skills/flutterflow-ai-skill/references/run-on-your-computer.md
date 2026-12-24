# Run the app on your own computer

A push changes the project in FlutterFlow. To see how the app really looks and works, run the exported code. It costs nothing, and it shows problems that a dry run cannot see: a button behind the keyboard, text that is hard to read, a wrong search.

How this page was checked (2026-12-24, on a Mac, with Flutter 3.47.8): we ran the export of a test app in Chrome and on an iPhone simulator, and installed a release build on an Android phone. Not tested: a real iPhone, Windows and Linux.

## What you need

| To run it on | You need |
|---|---|
| Chrome | Flutter and Chrome. We used Flutter 3.47.8. If `flutter pub get` says that your version is too old, run `flutter upgrade`. |
| An iPhone simulator | A Mac, Xcode with an iOS simulator, and CocoaPods |
| An Android phone or emulator | The Android SDK and Java. Both come with [Android Studio](https://developer.android.com/studio). |

`flutter doctor` tells you what is missing. Start with Chrome, because it needs the least.

## Steps

1. **Get the newest code.** A push exports it to `generated_code/` in the workspace. If somebody changed the project since then, run `flutterflow ai refresh-context <project-id>` first. `flutterflow ai codegen status` cannot tell you that: it does not see changes that somebody else made.
2. **Work in a copy.** The next export writes `generated_code/` again. Start in the workspace folder. `../app-run` must be a folder that does not exist yet:

   ```text
   cp -R generated_code ../app-run
   cd ../app-run
   flutter pub get
   ```

   Do this after every export, with a new folder name. A new page can need new packages. When we copied only the new `lib` folder, the code had errors such as `Target of URI doesn't exist`, because the list of packages (`pubspec.yaml`) was old.
3. **See which devices are ready:** `flutter devices`.
4. **Run it:** `flutter run -d chrome`, or use the name of a device from the list. Press `q` to stop.

**A mistake that you see here is fixed in the project, not in this copy.** Change it with a script or in the editor, push after the yes, and copy again.

A `flutter run` app is a *debug build*: slower, and more honest about mistakes. For example, it showed a red cross for a broken picture, and the web version showed nothing. For the last check on an Android phone, use a release build:

```text
flutter build apk --release
flutter install --release
```

**`flutter install` first removes an app with the same ID from the phone, together with everything that is saved in it.** On Android, `flutter run` does the same when the new build cannot be installed over the old one, for example because the app from the store has another signature. It does not ask first. Do not use either on a phone that has your real app from the store. An agent asks before it runs one of them on a phone.

## Put an Android phone on the cable

Turn on **Developer options** and **USB debugging** on the phone ([docs](https://developer.android.com/studio/debug/dev-options)), connect it, and allow the computer on the phone's screen. Turn USB debugging off when you are done.

An app that uses sign-in and Firestore talks to the real database, also from your computer. Use made-up users and test data.

## Errors we really had

| You see | What it means | What helped |
|---|---|---|
| `Failed to find target with hash string 'android-37' in: ...` | The Android platform that the project asks for is not installed. Our build failed with this only after 16 minutes. | Install the platform. Google calls it `android-37.0`, with `.0` at the end. In Android Studio it is in the **SDK Manager**. In the terminal: `sdkmanager "platforms;android-37.0"`. If that command is not found, first install **Android SDK Command-line Tools** in the SDK Manager. After that our build worked, without a change in the project. |
| `JAVA_HOME is set to an invalid directory` | The computer looks for Java in a place where it is not | Set `JAVA_HOME` to a Java folder that exists. We used Java 21. `flutter doctor -v` shows which Java it finds, and `flutter config --jdk-dir <folder>` sets it for Flutter. |
| `Target of URI doesn't exist: 'package:...'` | The packages do not fit the code | Copy the whole export again, then `flutter pub get`. |
| The first build takes very long | It downloads the build tools. Ours took 16 minutes, and the next one less than 2. | Wait. Look whether files still change before you stop it. |

An agent may read these errors and explain them. It asks before it installs something or changes a setting of the computer.

## What to look at

1. Every changed page, with real taps and with the **keyboard open**.
2. The Back button on Android, also when a sheet or a dialog is open. In our test it closed them and changed nothing.
3. Dark mode, and larger letters in the phone's settings.
4. Text with special characters, such as `&`, in every search field.
5. No internet: turn on airplane mode and try again.
6. Close the app and open it again. Is everything still there that should be?
