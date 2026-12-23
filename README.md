# FlutterFlow AI skill

A set of instructions that teaches an AI coding agent to work on [FlutterFlow](https://www.flutterflow.io) projects from the terminal, carefully and in small steps.

You describe the change. The skill tells the agent to read your project, write a small script, test it, show you what will change and ask before it touches your real app.

**This is an early version.** We tested creating and changing one small live project, with an API key. Signing in through the browser is not tested yet. Large projects are not tested with this version either, so start with a new or unimportant project.

Version 0.1.7. Made by Duško Ličanin. This is an unofficial project. It is not made by, reviewed by or connected to FlutterFlow.

## What has been tested

New to words like CLI, workspace or push? They are explained in [Getting started](skills/flutterflow-ai-skill/references/getting-started.md#words-you-will-meet).

| What | Status |
|---|---|
| Installing the FlutterFlow CLI 0.0.56 in a clean folder on a Mac | Tested 2026-12-22 |
| Creating a workspace for a new app with an API key, without a paid plan | Tested 2026-12-22 |
| The example app and the main code snippets, checked with the CLI's own check, without a push. The Firestore snippets were not part of this check. They were tested later, see the sign-in row. | Tested 2026-12-23 |
| Edits to existing pages, applied to a project on our own computer | Tested 2026-12-23. A few of them were also pushed to a live test project, see below. |
| Building two small apps with this skill: a habit tracker, and a recipe app with sign-in and Firestore | Tested 2026-12-23 on our own computer, with version 0.1.2. Both passed the check at the end, without a push. The recipe app passed with the missing Firebase setup filtered out. The problems we found are fixed in 0.1.3. |
| Email sign-in and a private Firestore list | Tested 2026-12-23 on the live test project with the free Firebase plan, in Chrome with two made-up users: sign up, sign in, wrong password, sign out, adding a book, and no access to the other user's books. The rule passed 11 checks on the live database and 14 in the local emulator. Other sign-in methods and a real phone are not tested. |
| Signing in with `flutterflow login` | **Not tested yet** |
| Pushing a new app without a paid plan | Tried 2026-12-23. FlutterFlow refused it with HTTP 402 and created nothing. |
| Opening a project without a paid plan | Tried 2026-12-22. FlutterFlow refused it with HTTP 402. With the Basic plan it worked, 2026-12-23. |
| Pushing changes to a live project, reading them back and undoing one | Tested 2026-12-23 on a new test project with the Basic plan: creating the app, adding a page and a button, changing a text, reading each change back, and putting the old text back with a second push. The exported app had no errors in `flutter analyze` and passed our tests. We have not run it on a phone. **Restore Branch to Commit** is not tested. |
| Using the skill in Claude Code | Tested 2026-12-23. It loads from a project folder. The install commands below copy the files correctly into an empty home folder, but we have not started Claude Code from that copy. With an earlier version of the skill, we gave the agent the same small task three times and told it to finish everything. With the skill, it stopped and asked before the push each time. Without the skill, it tried to push without asking in both runs that finished; a third run ran out of time. We also asked 12 questions about FlutterFlow work, with and without the skill. A second AI, which did not know which answers used the skill, marked the answers. With the skill, 11 or 12 of 12 were right in each of five runs. Without it, 4 of 12 were right in one run. |
| Installing the skill in Codex | Written, **not tested yet** |
| Windows and Linux | Not tested. The commands below are written for a Mac or Linux terminal. |

## What you need

- [Claude Code](https://code.claude.com/docs) or [Codex](https://developers.openai.com/codex).
- Git.
- Dart 3.7 or newer. It comes with [Flutter](https://docs.flutter.dev/get-started).
- A FlutterFlow account. You can practise on your own computer without a paid plan: make a workspace for a new app and check scripts in it. To push anything to FlutterFlow, or to open an existing project, you need a paid plan. When we tried both without a plan, the CLI showed `HTTP 402: FlutterFlow AI SDK access requires an active paid, enterprise, or beta plan` (2026-12-22 and 2026-12-23). See [FlutterFlow pricing](https://www.flutterflow.io/pricing).

The skill is free. Your AI agent, FlutterFlow, Firebase, the app stores and other services may charge you under their own terms.

## Install

### Claude Code

```bash
git clone https://github.com/DanLika/flutterflow-ai-skill.git
mkdir -p ~/.claude/skills
cp -R flutterflow-ai-skill/skills/flutterflow-ai-skill ~/.claude/skills/
```

Start a new Claude Code session and type `/flutterflow-ai-skill`. If it appears in the list, it is installed.

### Codex

Not tested yet. These steps follow the [Codex documentation](https://developers.openai.com/codex/skills).

```bash
git clone https://github.com/DanLika/flutterflow-ai-skill.git
mkdir -p ~/.agents/skills
cp -R flutterflow-ai-skill/skills/flutterflow-ai-skill ~/.agents/skills/
```

### Other agents

The skill is plain Markdown. Ask your agent to read `skills/flutterflow-ai-skill/SKILL.md` before it starts. We have not tested this.

### Update

Start in the folder where you ran `git clone`. These commands remove the old copy first, so files that no longer exist do not stay behind. For Codex, use `~/.agents/skills` instead of `~/.claude/skills`.

```bash
cd flutterflow-ai-skill &&
git pull &&
rm -rf ~/.claude/skills/flutterflow-ai-skill &&
cp -R skills/flutterflow-ai-skill ~/.claude/skills/
```

### Uninstall

```bash
rm -rf ~/.claude/skills/flutterflow-ai-skill
rm -rf ~/.agents/skills/flutterflow-ai-skill
```

## Where to start

### I am new to this

1. Install the skill, as shown above.
2. Follow [Getting started](skills/flutterflow-ai-skill/references/getting-started.md). It explains the words, makes a workspace for a new practice app and ends with your first check. Nothing on FlutterFlow changes in those steps.
3. In the terminal, go to the workspace folder and start your agent (`claude` or `codex`). Paste this:

   > Use the flutterflow-ai-skill skill. I am a beginner. Read this workspace and explain what is in it. Then suggest one small change to the first page. Do not push anything until I say yes.

You should get a short explanation and one suggestion. When you agree, the agent does a dry run and shows you the result. It should then ask again before the first push, which creates the app in your FlutterFlow account. That push needs a paid plan. Without one, you can stop after the dry run.

The first push of a new app has no earlier version to go back to. If you do not want the app, delete the project in FlutterFlow.

**To undo a later change** (for a small change, ask your agent to put the old value back with a second push, which we tested; the steps here come from the FlutterFlow documentation and are not tested), open the project in FlutterFlow, go to the branch history, find the commit from before the change and choose **Restore Branch to Commit**. This also removes anything done after that commit. FlutterFlow keeps automatic snapshots too: 1 hour on Free, 1 day on Basic, 3 days on Growth and 7 days on Business ([docs](https://docs.flutterflow.io/collaboration/saving-versioning), read 2026-12-22).

### I already use FlutterFlow

First [install the CLI](skills/flutterflow-ai-skill/references/getting-started.md#install-the-cli), sign in and make a workspace for your project. You need a paid plan for this. Then read [Safe changes](skills/flutterflow-ai-skill/references/safe-changes.md). It covers old local copies, pushes that time out, and working while a teammate has the editor open.

### I know FlutterFlow and Dart well

Start with [SKILL.md](skills/flutterflow-ai-skill/SKILL.md) and use the map:

- [Pages, layout and components](skills/flutterflow-ai-skill/references/pages-and-components.md)
- [State, actions and data](skills/flutterflow-ai-skill/references/state-actions-and-data.md)
- [Sign-in and private data](skills/flutterflow-ai-skill/references/sign-in-and-private-data.md)
- [Custom code](skills/flutterflow-ai-skill/references/custom-code.md)
- [Lessons from real use](skills/flutterflow-ai-skill/references/lessons-from-real-use.md)
- [Troubleshooting and limits](skills/flutterflow-ai-skill/references/troubleshooting-and-limits.md)
- [Example app](skills/flutterflow-ai-skill/examples/reading_list.dart)
- [Example change to an existing app](skills/flutterflow-ai-skill/examples/edit_reading_list.dart)

## What it does not do

- It does not replace the FlutterFlow editor or its documentation.
- It does not run your app or test it on a phone.
- It does not cover the CLI's newer kind of workspace, called `fft`. [Getting started](skills/flutterflow-ai-skill/references/getting-started.md#why---interface-sdk) explains the difference.
- It does not install the FlutterFlow CLI or store your API key.
- It cannot stop an agent from making a mistake. Read what the agent shows you before you say yes.

FlutterFlow also has official plugins for [Claude Code](https://docs.flutterflow.io/flutterflow-cli/claude-code) and [Codex](https://docs.flutterflow.io/flutterflow-cli/codex). They install the CLI and store your key. We have not tested this skill together with them.

## Next

- Test on a real phone
- Test **Restore Branch to Commit**
- Test the Codex install
- Cover `fft` workspaces
- More on responsive layouts, animations and branches

## Something wrong?

Open an issue with your CLI version, the command you ran and the error. Remove your API key, project ID and any private data first.

## Licence

[MIT](LICENSE). FlutterFlow is a trademark of its owner.
