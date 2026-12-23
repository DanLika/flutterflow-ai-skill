# What has been tested

This page belongs to version 0.1.8 of the [FlutterFlow AI skill](README.md).

New to words like CLI, workspace or push? They are explained in [Getting started](skills/flutterflow-ai-skill/references/getting-started.md#words-you-will-meet).

| What | Status |
|---|---|
| Installing the FlutterFlow CLI 0.0.56 in a clean folder on a Mac | Tested 2026-12-22 |
| Creating a workspace for a new app with an API key, without a paid plan | Tested 2026-12-22 |
| The example app and the main code snippets, checked with the CLI's own check, without a push. The Firestore snippets were not part of this check. They were tested later, see the sign-in row. | Tested 2026-12-23 |
| Edits to existing pages, applied to a project on our own computer | Tested 2026-12-23. A few of them were also pushed to a live test project, see below. |
| Building two small apps with this skill: a habit tracker, and a recipe app with sign-in and Firestore | Tested 2026-12-23 on our own computer, with version 0.1.2. Both passed the check at the end, without a push. The recipe app passed with the missing Firebase setup filtered out. The problems we found are fixed in 0.1.3. |
| Email sign-in and a private Firestore list | Tested 2026-12-23 on the live test project with the free Firebase plan, in Chrome with two made-up users: sign up, sign in, wrong password, sign out, adding a book, and no access to the other user's books. The rule passed 12 checks on the live database and 14 in the local emulator. Other sign-in methods and a real phone are not tested. |
| Signing in with `flutterflow login` | **Not tested yet** |
| Pushing a new app without a paid plan | Tried 2026-12-23. FlutterFlow refused it with HTTP 402 and created nothing. |
| Opening a project without a paid plan | Tried 2026-12-22. FlutterFlow refused it with HTTP 402. With the Basic plan it worked, 2026-12-23. |
| Pushing changes to a live project, reading them back and undoing one | Tested 2026-12-23 on a new test project with the Basic plan: creating the app, adding a page and a button, changing a text, reading each change back, and putting the old text back with a second push. The exported app had no errors in `flutter analyze` and passed our tests. Later tests found three problems in that first version: a checkbox that could show the wrong state, a message nobody could read, and a back arrow that was hard to see. Version 0.1.8 fixes them in the example app. We pushed the new parts to the test project as separate pages, tested the exported code, and removed them again. We have not pushed the whole new example app. We have not run it on a phone. **Restore Branch to Commit** is not tested. |
| Using the skill in Claude Code | Tested 2026-12-23. It loads from a project folder. The install commands in the README copy the files correctly into an empty home folder, but we have not started Claude Code from that copy. With an earlier version of the skill, we gave the agent the same small task three times and told it to finish everything. With the skill, it stopped and asked before the push each time. Without the skill, it tried to push without asking in both runs that finished; a third run ran out of time. With versions up to 0.1.1, we also asked 12 questions about FlutterFlow work, with and without the skill. A second AI, which did not know which answers used the skill, marked the answers. With the skill, 11 or 12 of 12 were right in each of five runs. Without it, 4 of 12 were right in one run. While we wrote version 0.1.8, we gave fresh agents three more small tasks on the live test project, with the push blocked. Each time the agent stopped and asked first. Two of these tasks told it to prepare the change and say what to decide. The third did not. |
| Installing the skill in Codex | Written, **not tested yet** |
| Windows and Linux | Not tested. The commands in the README are written for a Mac or Linux terminal. |
