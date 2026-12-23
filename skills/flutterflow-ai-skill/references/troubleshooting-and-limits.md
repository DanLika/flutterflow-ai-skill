# Troubleshooting and limits

Read the first error, not the last one. Later messages are often a result of the first.

## Errors

| You see | What it means | What to do |
|---|---|---|
| `command not found: flutterflow` | The CLI is not on your path | See [install](getting-started.md#install-the-cli) |
| `Unknown option for ...` | The command changed, or it has no such option | Run `flutterflow ai --help` |
| `No FlutterFlow AI workspace found` | You are in the wrong folder | `cd` into the workspace, or create one |
| `HTTP 402 ... requires an active paid, enterprise, or beta plan` | The account behind the key has no suitable plan | Stop. The user decides about the plan. Changing the script will not help. This also happens on the first push of a new app. |
| `Not signed in`, `No FlutterFlow credential`, HTTP 401 or a rejected key | No sign-in, or the key is wrong or was deleted | The user signs in again with `flutterflow login`. If an old key was saved, first follow [Sign out](getting-started.md#sign-out). |
| `A page or component named "HomePage" already exists` | A new project already has that page | Use another name, or edit the existing page |
| `Project uses Firestore but Firebase config files are not uploaded` | The script uses Firestore, but Firebase is not set up in the project | Set up Firebase in FlutterFlow first. For a new app, make the first push without Firestore, set up Firebase, then add Firestore in a second script. |
| `Typed SDK authoring validation failed` | The script names an existing page or widget as plain text | Use the generated names, such as `ff.Pages.homePage`. See [change an existing page](pages-and-components.md#change-an-existing-page). |
| `expected exactly one widget, found ...` | The text matches no widget, or several | Use a longer text or the widget's key |
| A widget cannot be found | The page changed, or the name is wrong | `inspect` the page again and use the current name |
| The push is refused because the project changed | Someone else saved first | Refresh, read the change, adjust the script |
| `Invalid kernel binary format version` | A compiled file was made by a different Dart version | See below |
| An error that names a pinned FlutterFlow version | The project is fixed to an older version. The CLI needs the latest stable one | The user decides whether to change the pin ([docs](https://docs.flutterflow.io/flutterflow-cli/build)) |

### `Recovery hints from previous failed run`

These lines describe an earlier run, not the one you just started. Look at the result of the current run.

### `Invalid kernel binary format version`

This happens when more than one Dart is installed and they disagree. Since version 0.0.46 the CLI can rebuild such a file by itself, so update once the current change is finished:

```bash
dart pub global activate flutterflow_cli
```

If the error stays, check which Dart your terminal uses with `which -a dart` and `dart --version`. Then run the `activate` command again with the one you want to keep.

### The first check is slow

The first `validate` or `run` compiles the SDK and downloads a validator of about 50 MB. On a busy Mac this took about two minutes. It is not stuck while it still prints lines. Run one command at a time in a workspace, because they wait for each other.

### The output says "apply and push now"

After a successful dry run, the CLI prints advice for agents to push at once. That is not the user's permission. Show the change and ask.

### Still stuck

```bash
flutterflow ai doctor
flutterflow ai support report
```

The support report leaves out your key and uploads nothing. Read it before you share it, because it describes your computer and your project.

## What a passed dry run does not tell you

- that the page looks right on a phone. In our test, a list with no height limit inside a Column passed.
- that custom code works when it runs. In our test, a custom function written the wrong way passed.
- that a database rule protects your data
- that the change reached the live project

Check each of these separately.

## What the CLI can and cannot do

The [official guide](https://docs.flutterflow.io/flutterflow-cli/build) lists the current scope.

**It can change:** pages, components, app state, theme, navigation, actions, custom code, API calls, data types, dependencies and native config files.

**It cannot:** run your app, create a Firebase project, store your secrets for you (a script can only name one that you stored) or submit to the app stores.

**It needs a person:**

- Unlocking or locking a native file such as `Info.plist`. Locking throws away your own version of the file. An agent must not add `--yes` to get past the question.
- Publishing a website. `flutterflow ai web-publish start` asks for approval, and publishing replaces the live site.

Before you say that something is impossible, check `flutterflow ai docs <topic>` for the installed version. New features arrive often.
