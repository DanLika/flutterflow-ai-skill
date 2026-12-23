# Getting started

## Words you will meet

| Word | Meaning |
|---|---|
| CLI | A program you use by typing commands in a terminal |
| Dart | The programming language that FlutterFlow scripts and Flutter apps use |
| Path | The list of folders where your terminal looks for programs |
| SDK | The FlutterFlow toolkit that the CLI downloads. It lets a Dart file describe your app. |
| Workspace | A folder on your computer for one FlutterFlow project. For a new app, the link is made by the first push. |
| `dsl/` | The folder in the workspace that holds your change scripts |
| Dry run | A test of a script that does not change your project |
| Push | Sending the change to your real FlutterFlow project |
| Commit | A saved state of the project that you can go back to |
| Branch | A separate copy of the project where you can try things |
| API key | A secret code that lets a program act as you. Treat it like a password. |

## What you need

- **Git**, to download the skill.
- **Dart 3.7 or newer.** It comes with Flutter. Check with `dart --version`. ([package page](https://pub.dev/packages/flutterflow_cli))
- **FlutterFlow Studio.** This is the visual builder that used to be called just FlutterFlow. The newer FlutterFlow app builder, where you describe an app in a chat, is a separate product, and this guide is not about it ([docs](https://docs.flutterflow.io/flutterflow-cli)).
- **A FlutterFlow account.** You need a paid plan to push anything or to open an existing project. On an account without one, both failed with error 402: `FlutterFlow AI SDK access requires an active paid, enterprise, or beta plan` (measured 2026-12-22 and 2026-12-23). See [current plans](https://www.flutterflow.io/pricing).

Without a paid plan you can still use an API key to create a local workspace for a new app and check scripts in it (tested 2026-12-22 and 2026-12-23). You cannot push that app to FlutterFlow or open an existing project.

## Install the CLI

```bash
dart pub global activate flutterflow_cli
flutterflow ai --help
```

If the shell says `command not found: flutterflow`, add Dart's tool folder to your path and open a new terminal:

```bash
echo 'export PATH="$HOME/.pub-cache/bin:$PATH"' >> ~/.zshrc
```

That line is for zsh, the default on a Mac. For bash on a Mac, use `~/.bash_profile`. On Linux, use `~/.bashrc`.

Run the `activate` command again to update the CLI. Updating also refreshes existing workspaces the next time you use them ([changelog](https://pub.dev/packages/flutterflow_cli/changelog), 0.0.41), so do not update in the middle of a task.

## Sign in

```bash
flutterflow login
flutterflow whoami
```

Your browser opens and you sign in as usual. You do not have to copy a key. This needs CLI 0.0.44 or newer ([changelog](https://pub.dev/packages/flutterflow_cli/changelog)). On a computer without a browser, use `flutterflow login --device-code`.

We read about this command in the changelog and its help text. We did not complete a browser sign-in for this release.

You can also use an API key from your [account page](https://app.flutterflow.io/account). FlutterFlow sometimes calls it an API token. If you are not signed in, `flutterflow ai init` asks for it when you run it yourself in a terminal. It does not ask when you add `--yes` or when an agent runs it. The input is hidden. Do not paste it into the chat with your AI agent, and do not use `--api-key`: other programs can read command arguments ([docs](https://docs.flutterflow.io/flutterflow-cli/codex)).

## Make a workspace

**For an existing project.** The project ID is the part after `/project/` in the editor's address. Put it in place of `<project-id>`, without the angle brackets.

```bash
flutterflow ai init my-app-workspace --interface sdk --project <project-id>
cd my-app-workspace
```

**For a new app.** This does not create anything on FlutterFlow yet. The first push does, and it needs a paid plan.

```bash
flutterflow ai init reading_list --interface sdk --yes
```

With a plan, the same command without `--yes` first shows a list of all your projects. Picking one of them links the workspace to that real project. `--yes` skips the list (tested 2026-12-23). It needs a saved sign-in, or the key in `FF_API_KEY`. If you do see the list, choose **Create a new project**.

`init` also connects FlutterFlow's own tools to the AI agents it finds on your computer. When you start the agent, it may ask whether to trust a server called `flutterflow_ai`. These tools can change your real project. The skill does not need them, so you can say no.

### Why `--interface sdk`?

The CLI has two kinds of workspace. For an existing project it picks the newer kind, `fft`, unless you ask for `sdk` ([changelog](https://pub.dev/packages/flutterflow_cli/changelog), 0.0.43). They use different files and different commands. This skill covers `sdk` only.

## Your first check

In a new-app workspace, check the starter script. This does not change anything on FlutterFlow. Download the validator first. This is needed once for each SDK version, and it can take a few minutes:

```bash
cd reading_list
flutterflow ai precache
flutterflow ai validate dsl/create.dart
```

Do not skip `precache` on a slow connection. A check stops after 30 seconds, and the download counts. The next check then starts the download from zero.

`validate` and `run --dry-run` do the same kind of check: they build the change and test it, and push nothing. Both need a browser sign-in or an API key. We tested with an API key. For a new app, the check worked without a paid plan. For an existing project you need the plan too, because the CLI first has to read the project.

Then start your AI agent in that folder. For Claude Code, type `claude`. Try this prompt:

> Use the flutterflow-ai-skill skill. Read this workspace and tell me in plain words what it would build. Do not push anything.

You should get a short description of one starter page. Nothing on FlutterFlow has changed.

## Next

- Read [Safe changes](safe-changes.md) before your first push.
- Open the [example app](../examples/reading_list.dart) to see a complete script.
- When you push a new app, the CLI creates the project and prints its ID. Keep that ID. You need it for every later change. Stay in the same workspace: it already has `dsl/edit.dart` for later changes. That script does not compile until the first push, because the push creates `lib/flutterflow_project.dart` with the names of your pages. Its sample change is for a page called `StarterPage`. If your app has no such page, replace that change first, or the script still does not compile.
- The workspace has a starter test in `test/app_test.dart`. When you replace the starter app, change the function and page names there too. `flutterflow ai test` runs it.

## Sign out

```bash
flutterflow logout --all
```

This clears the sign-ins and keys that the CLI keeps in your home folder. A workspace can hold its own copy of a key in `.flutterflow/.env`. Remove the line that starts with `FF_API_KEY` there, and in a `.env` file in the workspace folder. If you want to keep using the workspace, leave the other lines: they can hold the link to your project. The workspace's `.gitignore` already leaves both files out of Git, so do not force them in. If you set `FF_API_KEY` in your terminal, run `unset FF_API_KEY` and remove it from your terminal's settings file. The CLI uses that key before your sign-in. If a key was ever shown in a chat or a public file, also delete it on your account page and make a new one.
