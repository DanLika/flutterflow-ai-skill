# Wide screens and accessibility

A page that looks good on a phone can look wrong in a browser: buttons as wide as the window, and lines of text that are too long to read. Some people also use your app with a screen reader, large letters or only a keyboard.

How this page was checked: the page with cards was pushed to a test project with SDK 0.0.41+1 and looked at in Chrome at 375, 768 and 1440 wide (2026-12-24). It was not tried on a tablet. The advice for screen readers comes from the FlutterFlow docs: we did not use the app with VoiceOver or TalkBack.

## Wide screens

Three parts do most of the work:

```dart
DslWidget bookCard(String title) => Container(
  width: 160,
  padding: 16,
  color: Colors.secondaryBackground,
  borderRadius: 12,
  child: Text(title, style: Styles.titleMedium),
);

app.ensurePage(
  'WidePage',
  route: '/wide',
  body: Scaffold(
    body: Column(
      scrollable: true,
      padding: 16,
      children: [
        Container(
          width: double.infinity,
          alignment: Alignment.topCenter,
          child: Container(
            name: 'WideContent',
            width: double.infinity,
            child: Column(
              spacing: 16,
              crossAxis: CrossAxis.start,
              children: [
                Text('My books', style: Styles.headlineMedium),
                Text(
                  'Books that you want to read, and books you have finished.',
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final title in ['One', 'Two', 'Three', 'Four', 'Five'])
                      bookCard(title),
                  ],
                ),
                TextField(name: 'BookField', label: 'Title of a book'),
              ],
            ),
          ),
        ),
      ],
    ),
  ),
);
```

- **A maximum width.** `Container` has no maximum width when you create it. Set it in the same script, after `ensurePage`:

```dart
app.editPage('WidePage', (page) {
  page.update(
    page.findByName('WideContent'),
    (patch) => patch.maxSize(width: 600),
  );
});
```

  For a page that was there before this script, use the generated names: `ff.Pages.widePage` and the key of the widget.

- **The outer `Container`** is as wide as the window, and `alignment: Alignment.topCenter` puts the content in the middle. In our first try, only the column was centred with `CrossAxis.center`. That did nothing: the page stood at the left side of a wide window.
- **`Wrap` for cards.** The cards stand next to each other when there is room, and go to the next line when there is not.
- **`Expanded` in a row** shares the space. Do not give every part a fixed width.

To show a part only on some screens, use *Responsive Visibility* in the editor ([docs](https://docs.flutterflow.io/concepts/layouts/responsive)). The normal commands for a script do not have it. A hidden part is not a secret: never use this to protect data.

## Accessibility

- **An icon button has no words.** A screen reader cannot say what it does. Give it a *Semantic Label* in the editor: select the widget, then **Documentation & Accessibility** ([docs](https://docs.flutterflow.io/concepts/accessibility)). The normal commands for a script do not have it. The `patch` tool of the workspace has `semanticLabel`, but we did not test that, and it changes the real project at once, without a dry run. An agent needs a yes for that exact change first. We tried a `Tooltip` around the button instead: in the web version, the button still had no name for a screen reader.
- **At least 48 x 48** for everything that a finger must hit. In an `IconButton`, `size` is the size of the picture. The button around it is 40 when you leave `size` out, also in the examples of this skill, and 64 with `size: 48`. For a small picture in a button of 48, give the button a `name:` and add this after the page, in the same script: `app.editPage('NamesPage', (page) { page.update(page.findByName('DeleteButton'), (patch) => patch.size(width: 48)); });` (dry run, 2026-12-25).
- **Contrast:** at least 4.5 to 1 for normal text, and 3 to 1 for large text ([WCAG](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)). Check light and dark mode.
- **Never use only a colour** to say something. Add a word or an icon.
- **Large letters:** do not give a fixed height to a box with text. See [layout that fits](layout-that-fits.md).
- **Less movement:** see [animations](animations.md).

## Check it

1. Look at 375, 768 and 1440 wide. A normal Chrome window does not get as narrow as a phone. Open the developer tools, switch on the [device toolbar](https://developer.chrome.com/docs/devtools/device-mode) and type the width.
2. Use the page with only the Tab and Enter keys.
3. Try a screen reader: VoiceOver on iPhone, TalkBack on Android. **First learn how to switch it off,** because taps work differently while it is on. Then close your eyes. Can you finish the main task?
