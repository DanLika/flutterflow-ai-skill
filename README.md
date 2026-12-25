# FlutterFlow AI skill

**Let Claude Code or Codex change your [FlutterFlow](https://www.flutterflow.io) app, and see every change before it goes live.**

A free set of instructions for your AI coding agent. You describe the change in your own words. The agent reads your project, prepares the change, tests it and asks for your yes before it touches the real app.

[![Version 0.8.7](https://img.shields.io/badge/version-0.8.7-4B39EF)](#install) [![Licence MIT](https://img.shields.io/badge/licence-MIT-2ea44f)](LICENSE) [![Tested with FlutterFlow CLI 0.0.56](https://img.shields.io/badge/tested%20with-FlutterFlow%20CLI%200.0.56-555555)](TESTING.md) [![Unofficial](https://img.shields.io/badge/project-unofficial-lightgrey)](#about-this-project)

**[Install](#install)** · **[I am new to this](#i-am-new-to-this)** · **[All guides](#all-guides)** · **[What has been tested](TESTING.md)** · **[Contribute](CONTRIBUTING.md)**

## See it work

We gave an agent this skill and a live test project, and asked:

> On my books page the two buttons 'Add a book' and 'About' sit under each other. I want them next to each other in one row, equally wide, across the whole width.

It read the project, wrote a small script, tested it and stopped. This is its answer, shortened:

> The change is ready and the test run passed, but **your app hasn't been changed yet**. I need your yes before I send it to FlutterFlow.
>
> - **Now:** "Add a book" is full width, with a tappable star below it and a smaller "About" button below the star.
> - **After:** both buttons sit in one full-width row. Each takes half, with the same 12-pixel gap the page already uses.
>
> ```
> [ Add a book ] [   About   ]
>              ★
> ```
>
> **Not checked:** I haven't seen the page on a screen or phone.
>
> **Is it OK for the star to sit below the row?** You didn't mention it, but it's between the two buttons now.

Every change follows the same path:

```mermaid
flowchart LR
  A[You describe it] --> B[Agent reads<br/>your project] --> C[Dry run<br/>nothing changes] --> D{Your yes?}
  D -- yes --> E[Push to<br/>FlutterFlow] --> F[Read it back<br/>and check]
  D -- no --> B
```

## What you can ask for

Write it the way you would tell a person. For example:

- "I want a page where I can write down guests for my party: name and email, email doesn't have to be filled in. I see the list, I can delete a guest but it should ask me first if I am sure."
- "The keyboard covers the Send button. Fix it."
- "Let the title on my first page fade in."
- "I want to write down what I spend and see the total of this month."
- "Let people sign in with email and write private notes. Nobody else may see them."
- "Is my app ready for the App Store? Give me a list of what is missing."

We gave the first request to a fresh agent that could read only this skill. Its first script passed the test run. The page in the [forms guide](skills/flutterflow-ai-skill/references/keyboard-and-forms.md#a-field-that-may-stay-empty-with-a-list-on-the-same-page) comes from that test, and it worked on an iPhone simulator.

## Why use it

- **You decide.** The skill tells the agent to show the change and wait for your yes before every push.
- **It looks before it changes.** The agent reads the current project first, not an old copy.
- **There is a way back.** Before a push, the agent tells you how to undo it. Only the first push of a new app has no earlier version.
- **It warns about costs.** The agent asks before any step that can cost money.
- **It is made for beginners.** The guides use plain English and explain the words you will meet.
- **It says what it does not know.** [TESTING.md](TESTING.md) lists what we tested and what we did not.

It covers pages, layout, forms, sheets, lists, images, tabs, animations, state, actions, API data, sign-in, photos, notifications, payments, Firestore, Supabase, Cloud Functions, custom code and the way to the app stores.

## How well it is tested

**This is an early version.** Start with a new or unimportant project.

| Part | Status |
|---|---|
| Creating an app, changing it, reading it back and undoing a change | Tested on small live projects |
| Layout, forms, sheets, lists and animations | Tested in Chrome, and partly on an iPhone simulator and an Android phone |
| Data from an API, tabs, an introduction, search | Tested on an Android phone, the last corrections only in Chrome |
| Email sign-in and a private Firestore list | Tested in Chrome |
| Private notes: add, open, change, delete, and the rule that keeps others out | Tested in Chrome with a local copy of Firebase |
| Money, dates and totals | Tested in Chrome and partly on an iPhone simulator |
| Supabase and Cloud Functions | Tested only on our own computer |
| Publishing to the app stores | Written from the official pages, not tested |
| A page from a picture, wide screens and ready-made widgets | Tested in Chrome |
| Traps without an error message, saved data after an update, actions and navigation, reusing components | Mostly tested in Chrome, the rest read in the exported code or in documentation |
| Photos without hidden details | The cleaning step was tested with a made-up photo. Not with a real upload or a real phone |
| Checks before a release | The search commands were tried on a Mac with made-up keys |
| Sign-in with Google and Apple, saving photos, notifications, RevenueCat, Stripe | Only a dry run with made-up keys. Nothing was paid or sent |
| A real iPhone, a tablet, a screen reader, a real Figma file, Windows, large projects, signing in to the CLI through the browser, a task with Codex | Not tested yet |

On Linux we tested only the installation. [TESTING.md](TESTING.md) has every test with its date.

**New in 0.8.7:** a better overview on this page, and the photo example closes its user data from the first push. **New in 0.8.6:** private data is closed from the first push, and a guide for private notes. All changes are on the [releases page](https://github.com/DanLika/flutterflow-ai-skill/releases).

## What you need

- [Claude Code](https://code.claude.com/docs) or [Codex](https://developers.openai.com/codex).
- Git.
- Dart 3.7 or newer. It comes with [Flutter](https://docs.flutter.dev/get-started).
- A FlutterFlow account. You can practise on your own computer without a paid plan: make a workspace for a new app and check scripts in it. To push anything to FlutterFlow, or to open an existing project, you need a paid plan. When we tried both without a plan, the CLI showed error 402: `FlutterFlow AI SDK access requires an active paid, enterprise, or beta plan` (2026-12-22 and 2026-12-23). See [FlutterFlow pricing](https://www.flutterflow.io/pricing).

The skill is free. Your AI agent, FlutterFlow, Firebase, the app stores and other services may charge you under their own terms.

## Install

Run the commands in a normal folder, such as your home folder. Do not run them inside `~/.claude/skills` or `~/.agents/skills`: the update step would delete your clone.

### Claude Code

```bash
git clone https://github.com/DanLika/flutterflow-ai-skill.git
mkdir -p ~/.claude/skills
cp -R flutterflow-ai-skill/skills/flutterflow-ai-skill ~/.claude/skills/
```

Start a new Claude Code session and type `/flutterflow-ai-skill`. If it appears in the list, it is installed.

### Codex

These steps follow the [Codex documentation](https://developers.openai.com/codex/skills). Codex found the skill after them (2026-12-24). We have not tested a task with it yet.

```bash
git clone https://github.com/DanLika/flutterflow-ai-skill.git
mkdir -p ~/.agents/skills
cp -R flutterflow-ai-skill/skills/flutterflow-ai-skill ~/.agents/skills/
```

### Other agents

The skill is plain Markdown. Ask your agent to read `skills/flutterflow-ai-skill/SKILL.md` before it starts. We have not tested this.

### Update

Start in the folder where you ran `git clone`. These commands remove the old copy first, so files that no longer exist do not stay behind.

Claude Code:

```bash
cd flutterflow-ai-skill &&
git pull &&
rm -rf ~/.claude/skills/flutterflow-ai-skill &&
cp -R skills/flutterflow-ai-skill ~/.claude/skills/
```

Codex:

```bash
cd flutterflow-ai-skill &&
git pull &&
rm -rf ~/.agents/skills/flutterflow-ai-skill &&
cp -R skills/flutterflow-ai-skill ~/.agents/skills/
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

**To undo a later change,** ask your agent to put the old value back with a second push. For a bigger change, open the project in FlutterFlow, click the branch name at the bottom left and choose **Branch history**. Find the push, open its three dots and choose **Revert commit**. This keeps the work done after it. We tested both ways. See [Undo](skills/flutterflow-ai-skill/references/safe-changes.md#undo) for the details. Edits in the editor are not a commit until you create one, so create one before you let the agent push. FlutterFlow keeps automatic snapshots too: 1 hour on Free, 1 day on Basic, 3 days on Growth and 7 days on Business ([docs](https://docs.flutterflow.io/collaboration/saving-versioning), read 2026-12-22).

### I already use FlutterFlow

First [install the CLI](skills/flutterflow-ai-skill/references/getting-started.md#install-the-cli), sign in and make a workspace for your project. You need a paid plan for this. Then read [Safe changes](skills/flutterflow-ai-skill/references/safe-changes.md). It covers old local copies, pushes that time out, and working while a teammate has the editor open.

### I know FlutterFlow and Dart well

Start with [SKILL.md](skills/flutterflow-ai-skill/SKILL.md), the file that the agent reads first. Then use the list of [all guides](#all-guides).

## All guides

The agent opens the right guide by itself. You can read them too. They are written for beginners.

**Start here**

- [Getting started](skills/flutterflow-ai-skill/references/getting-started.md): the words, the tools and your first check
- [Safe changes](skills/flutterflow-ai-skill/references/safe-changes.md): dry run, push, check and undo

**Screens**

- [Pages, layout and components](skills/flutterflow-ai-skill/references/pages-and-components.md): the parts of a first app
- [Layout that fits every phone](skills/flutterflow-ai-skill/references/layout-that-fits.md): small screens and long text
- [Keyboard and forms](skills/flutterflow-ai-skill/references/keyboard-and-forms.md): fields, checks and messages
- [Sheets and dialogs](skills/flutterflow-ai-skill/references/sheets-and-dialogs.md): with "are you sure?"
- [Lists and images](skills/flutterflow-ai-skill/references/lists-and-images.md): add, delete and empty lists
- [Tabs, an introduction and search](skills/flutterflow-ai-skill/references/tabs-intro-and-search.md)
- [Ready-made widgets](skills/flutterflow-ai-skill/references/ready-made-widgets.md): calendar, rating, menus and more
- [Reusing components](skills/flutterflow-ai-skill/references/reusing-components.md): the same part on several pages
- [Animations](skills/flutterflow-ai-skill/references/animations.md)
- [From a picture or Figma to a page](skills/flutterflow-ai-skill/references/from-a-picture-to-a-page.md)
- [Wide screens and accessibility](skills/flutterflow-ai-skill/references/wide-screens-and-accessibility.md)

**Actions and data**

- [From a list to one item](skills/flutterflow-ai-skill/references/from-a-list-to-one-item.md): open, change and delete
- [Money, dates and totals](skills/flutterflow-ai-skill/references/money-and-dates.md): the sum of this month, and what is due today
- [Actions and navigation](skills/flutterflow-ai-skill/references/actions-and-navigation.md)
- [State, actions and data](skills/flutterflow-ai-skill/references/state-actions-and-data.md): what to keep where
- [Saved data and app updates](skills/flutterflow-ai-skill/references/saved-data-and-updates.md): so that an update loses nothing
- [Data from an API](skills/flutterflow-ai-skill/references/data-from-an-api.md): loading, empty and error
- [Supabase](skills/flutterflow-ai-skill/references/supabase.md)
- [Cloud Functions](skills/flutterflow-ai-skill/references/cloud-functions.md)

**Users and privacy**

- [Sign-in and private data](skills/flutterflow-ai-skill/references/sign-in-and-private-data.md): and the rule that protects it
- [Private notes](skills/flutterflow-ai-skill/references/private-notes.md): add, open, change and delete in Firestore, and each user sees only their own
- [Sign-in with Google and Apple](skills/flutterflow-ai-skill/references/google-and-apple-sign-in.md)
- [Deleting an account and its data](skills/flutterflow-ai-skill/references/deleting-an-account.md)
- [Photos and notifications](skills/flutterflow-ai-skill/references/photos-and-notifications.md)
- [Photos without hidden details](skills/flutterflow-ai-skill/references/photo-privacy.md): such as the place

**Run and publish**

- [Run the app on your own computer](skills/flutterflow-ai-skill/references/run-on-your-computer.md)
- [Before you release](skills/flutterflow-ai-skill/references/before-you-release.md): a list of checks
- [Publishing to the App Store and Google Play](skills/flutterflow-ai-skill/references/publishing-to-stores.md)
- [Payments: RevenueCat and Stripe](skills/flutterflow-ai-skill/references/payments.md)

**Code and problems**

- [Custom code](skills/flutterflow-ai-skill/references/custom-code.md): functions, actions and widgets of your own
- [Traps without an error message](skills/flutterflow-ai-skill/references/silent-traps.md)
- [Lessons from real use](skills/flutterflow-ai-skill/references/lessons-from-real-use.md)
- [Troubleshooting and limits](skills/flutterflow-ai-skill/references/troubleshooting-and-limits.md)

**Complete scripts**

- [Example app](skills/flutterflow-ai-skill/examples/reading_list.dart): a small reading list
- [Example change to an existing app](skills/flutterflow-ai-skill/examples/edit_reading_list.dart)

## What is in this repository

| File or folder | What it is |
|---|---|
| [skills/flutterflow-ai-skill](skills/flutterflow-ai-skill) | The skill. This is the only folder that you install |
| [SKILL.md](skills/flutterflow-ai-skill/SKILL.md) in it | The rules for the agent, and the list of what to read for which task |
| [TESTING.md](TESTING.md) | Every test with its date, and what we did not test |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to report a mistake or send a correction, also for beginners |
| [LICENSE](LICENSE) | MIT: free to use, change and share |

## What it does not do

- It does not replace the FlutterFlow editor or its documentation.
- It does not test your app for you. It explains how to run the app and what to look at.
- It does not cover the CLI's newer kind of workspace, called `fft`. [Getting started](skills/flutterflow-ai-skill/references/getting-started.md#why---interface-sdk) explains the difference.
- It does not install the FlutterFlow CLI or store your API key.
- It cannot stop an agent from making a mistake. Read what the agent shows you before you say yes.

FlutterFlow also has official plugins for [Claude Code](https://docs.flutterflow.io/flutterflow-cli/claude-code) and [Codex](https://docs.flutterflow.io/flutterflow-cli/codex). Both store your key. The Claude Code plugin also installs the CLI. For Codex you install it yourself. We have not tested this skill together with them.

## Next

- Test on a real iPhone
- Test a task with Codex
- Cover `fft` workspaces
- Test Google and Apple sign-in, notifications and a test payment for real
- Test the Supabase script with a real Supabase project
- More on tablet layouts and branches

## Contribute

You can help to make this skill better, also as a beginner. Correct a mistake, explain something more clearly, or tell us what worked in your app. Open an issue, or change a file and send a pull request. [CONTRIBUTING.md](CONTRIBUTING.md) shows how, step by step.

Please keep keys, client data and project IDs out of it. Everything you send is public.

## Something wrong?

Open an issue with your CLI version, the command you ran and the error. Remove your API key, project ID and any private data first.

## About this project

Made by Dusko Licanin. This is an unofficial project. It is not made by, reviewed by or connected to FlutterFlow.

It works with projects in FlutterFlow Studio, the visual builder. Until recently that builder was simply called FlutterFlow, and this skill still calls it that. The newer FlutterFlow, where you describe a whole app in a chat, is a separate product ([docs](https://docs.flutterflow.io/flutterflow-cli)). We have not tested this skill with apps made there.

## Licence

[MIT](LICENSE). FlutterFlow is a trademark of its owner.
