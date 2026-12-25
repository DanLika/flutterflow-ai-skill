# Animations

Use movement to show what changed, not as decoration. Short is better: 150 to 400 milliseconds.

How this page was checked: the snippets were pushed to a test project with SDK 0.0.41+1, and the exported app was used in Chrome in light and dark mode (2026-12-24). On an iPhone simulator and on an Android phone we only checked the still copy for less motion.

## Fade in and move up when the page opens

A widget gets its animation in an `app.editPage` block, not where you create it. For a page that you make in this script, put the block after the page, in the **same script**. Then one push is enough:

```dart
app.ensurePage(
  'WelcomePage',
  route: '/welcome',
  body: Scaffold(
    body: Column(
      padding: 16,
      children: [Text('Welcome to my books', name: 'WelcomeTitle')],
    ),
  ),
);

app.editPage('WelcomePage', (page) {
  page.update(
    page.findByName('WelcomeTitle'),
    (patch) => patch.animations([
      WidgetAnimation(
        trigger: AnimationTrigger.onPageLoad,
        effects: [FadeEffect(begin: 0, end: 1, durationMs: 400)],
      ),
    ]),
  );
});
```

We pushed a page with a fade, a slide and an animation after a tap this way, and the animations are in the exported app (2026-12-25). In Chrome, the box grew after the tap.

For a page that was there **before** this script, use the generated names instead. With a plain name, the script usually stops with a message that starts with `Use ff.Pages.` or with `Expected a generated FlutterFlow project handle`.

```dart
final title = ff.Pages.booksPage.widgets.byText('My books').single;

app.editPage(ff.Pages.booksPage, (page) {
  page.update(
    title,
    (patch) => patch.animations([
      WidgetAnimation(
        trigger: AnimationTrigger.onPageLoad,
        effects: [
          FadeEffect(begin: 0, end: 1, durationMs: 400),
          SlideEffect(beginDy: 40, endDy: 0, durationMs: 400),
        ],
      ),
    ]),
  );
});
```

We recorded this in Chrome: the title started about 23 pixels too low in the first visible picture, then moved up and became dark step by step.

- **`patch.animations([...])` replaces all animations of that widget.** Look with `inspect` first and write the ones you want to keep again. `patch.animations([])` removes them all.
- `beginDy: 40` starts 40 pixels lower. `beginDx` moves sideways.
- For several parts one after another, give each a larger `delayMs`: 0, 100, 200.
- Other effects are `ScaleEffect`, rotate, shake, blur, tint, tilt, flip and shimmer ([docs](https://docs.flutterflow.io/concepts/animations/widget-animations)).
- FlutterFlow can start an animation when the page loads or from an action. There is no "when it scrolls into view".

## Move something after a tap

Give the widget an animation with `onActionTrigger`, and start it by its name. Insert the new button **without** `onTap:` and add the action after it, as here. With `StartAnimation` in `onTap:` the dry run stops with `... has an Animation action but the animation widget is not set`.

```dart
final openButton = ff.Pages.booksPage.widgets.byText('Open').single;
final photo = ff.Pages.booksPage.widgets.all
    .where((w) => w.name == 'PhotoBox')
    .single;

app.editPage(ff.Pages.booksPage, (page) {
  page.update(
    photo,
    (patch) => patch.animations([
      WidgetAnimation(
        trigger: AnimationTrigger.onActionTrigger,
        applyInitialState: false,
        effects: [
          ScaleEffect(beginDx: 0.8, endDx: 1, beginDy: 0.8, endDy: 1, durationMs: 300),
        ],
      ),
    ]),
  );
  page.ensureInsertedAfter(
    openButton,
    Button('Bounce', name: 'BounceButton', width: double.infinity, height: 48),
  );
  page.ensureActions(
    page.findByName('BounceButton'),
    triggerType: FFActionTriggerType.ON_TAP,
    actions: [const StartAnimation('PhotoBox')],
  );
});
```

We recorded this in Chrome: after the tap the box went from 80 to 64 pixels at once, grew back and ended at exactly 80.

**Do not put two size effects one after another on the same widget.** Their sizes are multiplied. We tried 1 to 1.3 and then 1.3 to 1: the box jumped to 1.3 at the tap and stayed too big at the end.

## People who asked for less motion

Phones have a setting for less motion, because movement makes some people feel sick. There are two kinds. When the phone or browser says *no animations*, Flutter makes them almost instant: in Chrome with "reduced motion" on, our 400-millisecond fade was over in two pictures of a video instead of about ten. The iPhone's **Reduce Motion** is a separate value in Flutter ([docs](https://api.flutter.dev/flutter/dart-ui/AccessibilityFeatures/reduceMotion.html)), and we did not measure what Flutter does with it by itself. To be sure, read both and show a still copy:

```dart
final reduceMotion = app.customFunction(
  'reduceMotion',
  args: const {},
  returns: bool_,
  description: 'True when the phone asks for less motion.',
  code: '''
final features = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
return features.reduceMotion || features.disableAnimations;
''',
);
```

Make two copies of the part, one that moves and one that stays still. Show only one:

```dart
Text('My books', name: 'MovingTitle',
    visible: Not(CustomFunction(reduceMotion, args: const {}))),
Text('My books', name: 'StillTitle',
    visible: CustomFunction(reduceMotion, args: const {})),
```

Then add the animation to `MovingTitle` only. In Chrome with "reduced motion" on, on the iPhone simulator with **Reduce Motion** on, and on the Android phone with animations switched off, our test page showed the still copy. With the setting off it showed the moving one. For small fades this is not needed. Use it for things that slide, bounce, turn or repeat.

## Rules of thumb

- Never make the user wait for an animation before they can tap.
- Do not animate every row of a long list.
- Something that repeats without end takes attention and battery. Use it only while something loads.
- A part that fades in takes its space from the first moment, so what is below it jumps down at once.
- A widget that is hidden with `visible:` disappears at once. It cannot fade out that way. A button that you fade to 0 can [still be pressed](silent-traps.md#a-button-with-opacity-0-can-still-be-pressed).
