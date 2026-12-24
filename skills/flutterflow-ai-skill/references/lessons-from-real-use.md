# Lessons from real use

Before you change a project with anything on this page, follow [Safe changes](safe-changes.md): dry run, ask the user, know the way back, read the result back.

These are the problems that came back most often while we worked on real FlutterFlow projects. Most of them were seen with earlier CLI versions and are not repeated with 0.0.56. The error texts are the CLI's own.

Contents
- Before you build
- Read without changing
- Stop the script when something is not as expected
- Custom code that is already in use
- Components
- Actions and conditions
- Raw changes with `app.raw`
- When the server says no

## Before you build

- **Copy what already works.** Look for a page, row or button in the same project that does the same job. Copy its spacing, corner radius, border, colours and visibility, and change only the text and the options. A new one made from memory almost always looks a little different.
- **Use the widget's own settings.** Space between items is `spacing:` on the Column or Row, not an empty Container. Padding, border and shadow go on the widget itself.
- **Go from simple to difficult:** a FlutterFlow widget, then an image for decoration, then a well-kept package, and custom code last.
- **Fix the project, not the export.** A repair in `generated_code/` is gone after the next push.
- **The user's own edits win.** If a value in the live project differs from your old script, ask. Do not put the old value back.
- **One page first.** When the same change is needed on many pages, do one, let the user look at it on a phone, then do the rest.

## Read without changing

`inspect` answers most questions. When it does not show a value, use a script that prints it and then stops on purpose:

```dart
app.raw((project) {
  for (final page in project.widgetClasses.values) {
    print(page.name);
  }
  throw StateError('READ_DONE: nothing was pushed');
});
```

Run it with `--dry-run` as well. The run ends with your own message as an error. That is what you want.

- Widget keys can change after somebody edits or rebuilds a page. Read them again right before you use them.
- An empty answer is not proof that nothing is there. Search once for something you know exists, to see that the search works.

## Stop the script when something is not as expected

A script written an hour ago may meet a different page. Check first, change second:

```dart
app.raw((project) {
  final pages = project.widgetClasses.values
      .where((c) => c.name == 'BooksPage')
      .toList();
  if (pages.length != 1) {
    throw StateError('expected one BooksPage, found ${pages.length}');
  }
});
```

- `No element` means that nothing matched. `Too many elements` means that more than one did. Do not solve it with `.first`. Find out which one is right.
- Let the script stop if the new widget is already there. Then a second run cannot add it twice.
- Find things by name or key, not by "the last child" or by colour.

## Custom code that is already in use

- **List every place that uses it.** Search the export, for example `grep -rn "ProgressDots(" generated_code/lib`. Show the list to the user before the push. Test every place afterwards, not only the screen you fixed.
- **A new setting must not change old screens.** Let it be empty, and let empty mean "as before".
- **An update replaces the whole code.** Read the live code right before the change and compare it with the copy you started from. If they differ, somebody else changed it, so stop.
- **An update is not compiled.** After the push, refresh, then run `flutter pub get` and `flutter analyze` inside `generated_code`. A broken widget can stop the whole app from building.
- **Fonts:** a font name in custom code must be exactly the name in `pubspec.yaml`. A wrong name gives no error, only a different font.
- **Pictures:** a file that only custom code mentions may not be included in the app. Use it in an Image widget too, or load it from an address.

## Components

- Before you remove a button or a text, check whether it was the last thing that used a parameter. If so, the dry run stops with `... declared but not referenced in widget tree`. Remove the parameter in the same change, together with every place that passes it.
- A component that other pages use is shared code. List and test those pages.

## Actions and conditions

- `Conditional execution for action is improperly set`: write the condition as a comparison, such as `Equals(State('done'), true)`. If it is a raw change, the variable also has to know which page or widget it belongs to. Copy the shape of a condition that already works in the same project.
- `... value that is not properly set`: often the type is wrong, and the message does not say so. We saw it in raw changes, when an image field got a `string` instead of an `imagePath`, and when a custom function had no value for one argument. In a normal script, 0.0.56 names the missing argument itself: `Missing custom function argument(s)`.
- `Name ... already in use`: two actions save their result under the same name. This happens after copying an action in a raw change. Give the copy its own name. In a normal script, 0.0.56 renames the second one itself and prints a note.
- `... has an Animation action but ... is not set`: the widget has no animation that an action can start. Give it one: `page.update(widget, (patch) => patch.animations([WidgetAnimation(trigger: AnimationTrigger.onActionTrigger, applyInitialState: false, effects: [FadeEffect(begin: 0, end: 1, durationMs: 300)])]))`. An animation that starts with the page does not count. `patch.animations` replaces all animations of that widget, so repeat the ones you want to keep. For a Lottie widget use `ToggleLottie`, and for a Rive widget `ToggleRive`. Keep `applyInitialState: false`. Without it, a widget that fades in from 0 stays invisible until somebody starts the animation, and the dry run does not warn you. The same message also appears when you insert a new button with `StartAnimation` in its `onTap:`. Insert the button without `onTap:`, then add the action in the same script: `page.ensureActions(page.findByName('FadeButton'), triggerType: FFActionTriggerType.ON_TAP, actions: [StartAnimation('GreetButton')])`. We pushed both to a live test project and saw the animation in Chrome (2026-12-24).
- If you add `If` steps, test both answers. Test a quick double tap too.

## Raw changes with `app.raw`

Use `app.raw` only when the normal edits cannot do it. It skips the script's own checks of names, types and arguments. The project check still runs, but it does not catch everything.

- `Attempted to change a read-only message`: this part was never set, so you are holding a fixed default. Assign a new object. The new object replaces everything, so repeat the values you want to keep.
- `NoSuchMethodError` or `Unknown field name`: the name is a guess. Look at the real widget with `flutterflow ai inspect <project-id> --node <key> --raw`, and at the helper calls with `flutterflow ai docs api-surface`. `docs symbol` knows only the names of normal scripts, not those of raw changes.
- `Dimensions not specified`: a custom widget lacks the hidden `dimensions` setting, usually because a raw change placed it. Place it with the normal script instead, which adds that setting. If the error stays, the widget itself lacks the setting. Call `updateCustomWidget` with the settings it has now, `parameters: live.parameters.toList()`, which adds it. Then place the widget again (dry run, 2026-12-23). To give it a size, put it inside a Container that has a width and a height.
- `Typography patches are not supported for RichText`: each part of a RichText has its own style. Change it in the editor, or replace it with a plain Text.
- After the push, look for the new value in the export. A raw change can pass everything and still do nothing.

## When the server says no

- `Too Many Requests` (429): wait about a minute. Reading counts too, so make one request at a time. If it happened during a push, first [look at the project](safe-changes.md#if-the-push-timed-out-or-crashed), because the change may already be there.
- `Project has been modified since you fetched it`: somebody saved in between. Refresh, read what they changed, and do a new dry run. Do not repeat the old push until it goes through.
- `Bad Gateway`, `Request timed out`, `Connection closed`: the same rule. Look first, then decide.
- `flutterflow ai history` shows the finished runs of this workspace. A run that was stopped or hung can be missing, so a missing run does not mean that nothing was sent. Read the project with `inspect` before you push again.
