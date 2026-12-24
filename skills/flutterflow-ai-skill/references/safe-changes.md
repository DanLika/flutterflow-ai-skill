# Safe changes

Some advice here says "in our projects". That comes from real pushes with earlier CLI versions, up to 0.0.49. We have not repeated those pushes with 0.0.56.

## Three things that look the same

| What | What it is | When it can be wrong |
|---|---|---|
| The project on FlutterFlow | The real app | Never. This is the source of truth. |
| The local project files and `PROJECT_CONTEXT.md` | A copy from your last refresh | After any edit made somewhere else |
| `generated_code/` | Flutter code from the last export | After any edit made somewhere else, or when an export failed |

Check the copies before you rely on them:

```bash
flutterflow ai context-check          # is the local copy behind?
flutterflow ai refresh-context <project-id>
flutterflow ai codegen status         # did the last export work?
```

`codegen status` does not ask FlutterFlow. It can say `fresh` after somebody else's edit. `refresh-context` renews both copies. `context-check` can say `Up to date` after somebody restored a commit or merged a branch. Always run `refresh-context` after either one.

## Before a push

1. Read the current page or component with `inspect`.
2. Write a script that changes only what was asked.
3. Do a dry run. It checks the script and pushes nothing:

   ```bash
   flutterflow ai run dsl/rename_button.dart --project-id <project-id> --dry-run
   ```

4. Tell the user the project ID, the page, the old value, the new value and how to undo it. Wait for a yes.

Use a new file for each change. Copy the starter `dsl/edit.dart` and replace the change inside it. An old script still contains old changes, and running it applies them again. Read any script before you run it.

## Push and check

```bash
flutterflow ai run dsl/rename_button.dart --project-id <project-id> --commit-message "Rename the save button"
flutterflow ai inspect <project-id> --page SettingsPage
```

Look for a line that starts with `Pushed project`. In our projects, a run that ended without that line had sometimes changed nothing, even though it looked successful. Then read the page back and find the new value. `inspect` with a project ID asks FlutterFlow, so it shows the live page.

After that, open the project in FlutterFlow and look at the page. Reload any editor tab that was open during the push, so it does not show the old version.

## If the push timed out or crashed

Do not run it again yet. The push can finish even when your terminal does not. In our projects this happened after a timeout, after a full disk and after a failed export.

1. Read the page from the server with `inspect`.
2. If the change is there, refresh your local copy. You are done.
3. If it is not there, find the reason. Wait a moment and look once more. Then do a new dry run, ask the user again, and push once.

**If it was the first push of a new app,** you may not have a project ID yet. Look for the app in your project list on FlutterFlow. If it is there, open it and take the ID from the address. Pushing again could create a second app.

Some changes are not safe to repeat. Changing a label twice gives the same label. Adding a button twice can give two buttons, or put your old version over a button that somebody has changed since. This is also true for a command whose name starts with `ensure`.

## Undo

Every push appears as a commit in FlutterFlow ([docs](https://docs.flutterflow.io/flutterflow-cli/build)). The first push of a new app has nothing before it to go back to. If you do not want that app, delete the project in FlutterFlow. For every later push, follow the steps below.

**First make sure that there is something to go back to.** Edits made in the FlutterFlow editor are not a commit until somebody creates one. Saving with **Cmd + S** does not create one either. To create one on a Mac, click an empty part of the editor, press **Cmd + Enter**, write a message and press **Commit**. Ask the user to do this before your push if anybody edited there since the last commit. In our test, FlutterFlow also made a commit called `Before agent step` by itself when we pushed over an edit without a commit. We saw this once, so do not count on it.

There are three ways back. We tested all of them on a live test project (2026-12-24, second push 2026-12-23).

| What you want | Use |
|---|---|
| Put one small value back | A second push with the old value |
| Take back one push and keep the work done after it | **Revert commit** |
| Put the whole project back to an earlier state | **Restore branch to commit** |

For the last two, the user works in the FlutterFlow editor:

1. Click the branch name at the bottom left, usually **main**. Then choose **Branch history**. Every push is there under its commit message.
2. Move the mouse over the commit and open the three dots, **Commit options**.
   - **Revert commit:** choose it on the push you want to take back. A page with the changes opens. Nothing happens until you press the blue **Revert** button. Read **Merged View** first. In our test, a text that was changed later on another page stayed as it was.
   - **Restore branch to commit:** choose it on the last commit you want to keep. FlutterFlow asks once more. **This removes everything that was done after that commit**, including other people's work and edits without a commit.
3. Run `flutterflow ai refresh-context <project-id>` before the next script, and read the page again.

Both make a new commit and leave the old ones in the list. So you can also revert a restore. We did that, and the page was back as before.

**To take back a page that you added,** first remove every button that opens it, then remove the page with `app.removePage('AboutPage')`. Both can be in one script. If a button still opens the page, the dry run stops with `Navigate action for ... set to page that doesn't exist`. We removed pages from a live test project, one of them together with its button in the same script, and the rest of the app still worked (2026-12-24). Do not remove a page that is the start page or the sign-in page. For the start page, the dry run stops with `Entry Page is not an existing page in the project`.

Automatic snapshots are another way back, but they do not last long ([docs](https://docs.flutterflow.io/collaboration/saving-versioning), read 2026-12-22):

| Plan | How far back |
|---|---|
| Free | 1 hour |
| Basic | 1 day |
| Growth | 3 days |
| Business | 7 days |
| Enterprise | Set per customer |

The [pricing page](https://www.flutterflow.io/pricing) also uses newer names: Growth is Pro there, and Business is Max (read 2026-12-23).

You find the snapshots in the editor, next to **Branch history**. **Preview** is next to each one. **Revert** asks once more and then puts the whole project back to that moment. In our test (2026-12-24) this worked, but it did not make a commit, and the dialog says that it cannot be undone. So create a commit first.

Before a risky change, create a commit in the editor and write down its ID, or work on a branch. A new branch needs the Growth plan or higher. Commits work on every plan ([docs](https://docs.flutterflow.io/collaboration/branching)).

Restoring the project does not bring back data deleted from Firebase or Supabase, and does not change rules that were already deployed there. If you had set **Exclude** for a collection after that commit, the restore removes the setting. Set it again before anyone deploys the rules from FlutterFlow.

## Working beside other people

The CLI downloads the project again when a push starts. It does not warn you about edits that someone made between your last read and that moment. So read the page again right before the push.

If someone saves during the push, there are two cases (read in the SDK source, 2026-12-23). When you both changed the same page or component, or the theme, the push stops. That is protection, not a fault. Refresh, read what they changed, and adjust your script. Do not look for a way to force it. When they changed something else, the CLI can run your script again on their version and push.

**This check does not see everything.** It does not compare custom code, API calls, collections, rules, sign-in settings or the navigation bar. It does not notice a restored commit, a merged branch or a direct YAML change at all, even on the same page. It also misses a change inside an existing data type, enum, app state field, app event or shared action block. There your script can replace their change without a warning. Do not push such a change while someone else is editing. For custom code, let the script [compare the live code first](custom-code.md#changing-code-that-already-exists).

After every push, read the page back and check that both your change and theirs are there.

- Use one script at a time on one project.
- Keep a person's newer edits, even if your older script says something else.
- Prefer a small change to an existing page over rebuilding the page. A rebuilt page loses edits that were not in your script.
- For bigger work, use a branch, if the plan allows it. A branch has its own project ID ([docs](https://docs.flutterflow.io/flutterflow-cli/build)), so check which one you are about to change. `flutterflow ai branch current` can answer `unknown`. Then open the branch in the editor and compare the ID in its address with your `--project-id`.
