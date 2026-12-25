# Troubleshooting and limits

Read the first error, not the last one. Later messages are often a result of the first.

## Errors

| You see | What it means | What to do |
|---|---|---|
| `command not found: flutterflow` | The CLI is not on your path | See [install](getting-started.md#install-the-cli) |
| `Unknown option for ...` | The command changed, or it has no such option | Run `flutterflow ai --help` |
| `No FlutterFlow AI workspace found` | You are in the wrong folder | `cd` into the workspace, or create one |
| `HTTP 402` or `(402)`, with `... requires an active paid, enterprise, or beta plan` | The account behind the key has no suitable plan | Stop. The user decides about the plan. Changing the script will not help. This also happens on the first push of a new app. |
| `API key is required. Pass --api-key <key>.` | You are not signed in, and `init` could not ask for a key. This happens with `--yes`, and always when an agent runs the command | Sign in with `flutterflow login`, then repeat the command. Or the user runs `init` without `--yes` in their own terminal and types the key into the hidden prompt. Do not use `--api-key`, although the message suggests it. |
| `Not signed in`, `No FlutterFlow credential`, HTTP 401 or a rejected key | No sign-in, or the key is wrong or was deleted | The user signs in again with `flutterflow login`. A key in `FF_API_KEY` is used before the sign-in, so remove a wrong one first with `unset FF_API_KEY`. If an old key was saved, first follow [Sign out](getting-started.md#sign-out). |
| `A page or component named "HomePage" already exists` | A new project already has that page | Use another name, or edit the existing page |
| `... but Firebase config files are not uploaded` (the start of the line names what you used, such as `Project uses Firestore` or `Project uses Firebase Auth`) | The script uses Firebase, but Firebase is not set up in the project | The user sets up Firebase in FlutterFlow and stays on the free Spark plan, unless they choose Blaze. For a new app, first push the pages without sign-in and without Firestore, then add both in a second script. See [the order](sign-in-and-private-data.md#the-order-for-a-new-app). |
| `TYPED_SDK_STALE: workspace SDK refresh failed` or `Refusing to install build ... Pass --allow-rollback` | The SDK in this workspace could not be updated, often because another workspace on this computer already uses a newer build | Finish or note the current change. Then run `flutterflow ai upgrade` in this workspace and repeat the check (tested 2026-12-23). Do not pass `--allow-rollback`, even though the message suggests it. |
| `TYPED_SDK_STALE` as a warning in `flutterflow ai trace latest` or in the answer of an MCP tool, after a push that worked | The push worked, but the local names were not updated | Do not push again. Run `flutterflow ai refresh-context <project-id>`. |
| `TYPED_SDK_STALE: typed project SDK regeneration failed` | The command stopped before your script started. This run pushed nothing | Run `flutterflow ai refresh-context <project-id>`. Then do the dry run again, and ask again before the push. |
| `DSL execution exceeded its wall budget`, exit code 124, in the stage `download-validator` | The download took longer than the 30 seconds a script may run | Run `flutterflow ai precache` and wait until it says that the validator is cached. Then repeat the check. In another stage, look for an endless loop in your script. If it happened during a push, first [look at the project](safe-changes.md#if-the-push-timed-out-or-crashed). |
| `Use ff.Pages.… instead of …`, `Use Navigate(ff.Pages.…) instead of …` or `Typed SDK authoring validation failed` | The script names an existing page or widget as plain text | Use the generated names, such as `ff.Pages.homePage`. See [change an existing page](pages-and-components.md#change-an-existing-page). |
| `Default values are not supported for type ListType` | A list in the state got a start value in the script | Leave the value out, and add the rows with actions when the page loads |
| `Failed to find target with hash string 'android-37'`, or another error while you build the exported app | Something is missing on this computer. The project itself is fine | See [errors we really had](run-on-your-computer.md#errors-we-really-had) |
| `Member not found: 'guestsPage'` | The generated names do not have this page yet. Most often the script that makes the page was not pushed, only tried with a dry run | Push the first script after the user's yes. The names are updated by the push. Then do the dry run of the second script. Or put both changes in one script and use the plain name of the page, as in [settings after the widget is made](pages-and-components.md#some-settings-only-work-after-the-widget-is-made). If the page is already in the project, run `flutterflow ai refresh-context <project-id>`. |
| A warning: `This color could use the theme's "Info" color` | The letters of a button have a fixed colour, not a colour from the theme | The push works. But look at the button in dark mode: white letters on a light button are hard to read. See [dark mode](pages-and-components.md#the-usual-parts-of-a-first-app). |
| A warning: `Dynamic ListView enables shrinkWrap` | The list builds all its rows at once | Fine for a short list inside a page that scrolls. For a long list see [lists](lists-and-images.md#long-lists). |
| `expected exactly one widget, found ...` | The text matches no widget, or several. The search uses the local copy of the project | `found 0`: run `flutterflow ai refresh-context <project-id>`, then check the text with `inspect`. More than one: use a longer text or the widget's key |
| `Move plan creates an ancestry cycle`, or a change that lands on the wrong widget | The script inserted or removed something first, so the name you use now points to another widget. Or you move a widget into itself or into something inside it | Find the widget with `page.findByKey(addButton.key)`. In the second case, choose another destination. See [change an existing page](pages-and-components.md#change-an-existing-page). |
| `Entry Page is not an existing page in the project` | The script removes the start page | Keep that page, or first make another page the start page |
| `When Nav Bar exists, Logged In Page specified in Auth settings must have or display a Nav Bar.` | The app now has a bottom menu, but the page that opens after sign-in is not in it | Add that page to the menu, or let a page from the menu open after sign-in |
| A widget cannot be found | The page changed, or the name is wrong | `inspect` the page again and use the current name |
| The push is refused because the project changed | Someone else saved first | Refresh, read the change, adjust the script |
| `Too Many Requests` (429) | Too many requests in a short time, reading included | Wait about a minute, then one request at a time. During a push, look at the project first |
| `Attempted to change a read-only message`, `Conditional execution for action is improperly set`, `Dimensions not specified`, `declared but not referenced`, `No element` | A problem inside the script | See [lessons from real use](lessons-from-real-use.md) |
| `Invalid kernel binary format version` | A compiled file was made by a different Dart version | See below |
| An error that names a pinned FlutterFlow version | The project, or the main project of this branch, is fixed to another version than the latest stable one. That can be an older version or **Next stable release** | The user decides whether to change the pin ([docs](https://docs.flutterflow.io/flutterflow-cli/build)) |

### `Recovery hints from previous failed run`

These lines describe an earlier run, not the one you just started. Look at the result of the current run.

### `Invalid kernel binary format version`

This happens when more than one Dart is installed and they disagree. Since version 0.0.46 the CLI removes such a file by itself and goes on ([changelog](https://pub.dev/packages/flutterflow_cli/changelog)), so update once the current change is finished:

```bash
dart pub global activate flutterflow_cli
```

If the error stays, check which Dart your terminal uses with `which -a dart` and `dart --version`. Then run the `activate` command again with the one you want to keep.

### The first check is slow

The first `validate` or `run` compiles the SDK and downloads a validator. `flutterflow ai precache` does the download separately, so use it first. A check that stops with exit code 124 while downloading will not get further by repeating it. Run one command at a time in a workspace, because they wait for each other.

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

**The CLI commands alone cannot:** run your app on your phone or computer, create a Firebase project, store your secrets for you (a script can only name one that you stored) or submit to the app stores.

`flutterflow ai test-pilot run` can test a web build of your app on FlutterFlow's servers. It uses paid credits, so ask the user first.

**It needs a person:**

- Unlocking or locking a native file such as `Info.plist`. Locking throws away your own version of the file. An agent must not add `--yes` to get past the question.
- Publishing a website. Ask the user before you run `flutterflow ai web-publish start`. Publishing replaces the live site. FlutterFlow normally asks a person to approve it, but an older server publishes at once.

Before you say that something is impossible, check `flutterflow ai docs <topic>` for the installed version. New features arrive often. `flutterflow ai docs` alone lists the topics. There is no topic for data, sign-in or API calls. For one name use `flutterflow ai docs symbol FirestoreQuery`, and to search use `flutterflow ai docs search "delete a document"`.
