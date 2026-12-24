# Layout that fits every phone

Most layout problems come from one question: **who decides how high or wide this part may be?** This page has shapes that work, and the mistakes they prevent.

How this page was checked: the snippets with SDK 0.0.41+1 were pushed to a test project, and the exported app was used in Chrome at 390 x 844 in light and dark mode, and at 320 x 420 in dark mode (2026-12-24). It was also used on an iPhone 16 simulator with iOS 26.4, and as a release build on a Samsung phone with Android 14. It was not tried on a real iPhone.

## A page with a part that scrolls and a button that stays

```dart
app.ensurePage(
  'NotesPage',
  route: '/notes',
  body: Scaffold(
    body: Column(
      children: [
        Container(padding: 16, child: Text('Book notes', style: Styles.titleLarge)),
        Expanded(
          Column(
            name: 'NotesPart',
            scrollable: true,
            spacing: 12,
            padding: 16,
            children: [
              // Your content.
            ],
          ),
        ),
        Container(
          padding: 16,
          child: Button(
            'Done',
            name: 'DoneButton',
            width: double.infinity,
            height: 48,
            onTap: const NavigateBack(navigateToRootPageOnFailure: true),
          ),
        ),
      ],
    ),
  ),
);
```

`Expanded` gives the middle part the height that is left. The title and the button keep their place.

**Without `Expanded`** the middle part becomes as high as its content. In our test page with 14 long notes, the button was pushed below the edge of the screen, and nobody could reach it. The dry run passed both versions, so it does not find this mistake.

## Which one do I use?

| You have | Use |
|---|---|
| A few blocks that may be higher than a small phone | `Column(scrollable: true, ...)` |
| A list from data | `Expanded(ListView(...))` in a Column |
| A list inside a part that already scrolls | `ListView(shrinkWrap: true, scrollPhysics: ScrollPhysics.never, ...)`, for short lists only |
| Things next to each other that do not fit on a small phone | `Wrap(...)`: it starts a new line |
| A row the user moves sideways | `Row(scrollable: true, ...)` or `ListView(horizontal: true, ...)` with a fixed height around it |

We tested the first two rows. The others follow Flutter's own rules for these widgets, and we did not test them in this round.

Never put `Expanded` inside a part that scrolls in the same direction. A scrolling part has no end, so "the height that is left" does not exist there.

A list with `shrinkWrap: true` builds all its rows at once, so a long one is slow.

## Text beside an icon

```dart
Row(
  spacing: 12,
  crossAxis: CrossAxis.start,
  children: [
    Icon('menu_book'),
    Expanded(Text('A long note that needs more than one line.')),
  ],
)
```

`Expanded` lets the text use the rest of the line and then wrap. `crossAxis: CrossAxis.start` keeps the icon at the first line. Without `Expanded` the text stays on one line and runs off the screen.

## Text that is too long

```dart
Text(book['title'], maxLines: 1, overflow: TextOverflow.ellipsis),  // cuts with ...
Text(book['title']),                                                // wraps
```

Cut a text only when the user can read all of it somewhere else, for example on the detail page. Do not cut prices, error messages or the text of a button.

## Sizes

- Do not give a page or a card a fixed width such as `390`. That is the width of one phone. Use `double.infinity`, `Expanded` and padding.
- Do not give a box with text a fixed height. The text can be longer in another language, or bigger because the user chose large letters.
- Fixed sizes are fine for icons, pictures and the height of a button (`48`).
- On a tablet or in a browser, a text over the full width is hard to read. In the FlutterFlow editor you can show different parts on different screen sizes ([docs](https://docs.flutterflow.io/concepts/layouts/responsive)).

## The notch and the home bar

Phones keep some space at the top and bottom for the camera, the clock and the home bar. FlutterFlow has a **Safe Area** setting for each page, which keeps your content out of there ([docs](https://docs.flutterflow.io/resources/ui/pages/properties)). The pages from our script had it on. A browser does not show this problem, so look at the page on a phone or a phone simulator.

## Check it

How to run the app in a browser or on a phone: [run the app on your own computer](run-on-your-computer.md).

Look at every changed page like this:

1. A small phone (320 x 640), a normal one (390 x 844) and a wide window.
2. The longest text you expect, and an empty list.
3. Light and dark mode. Look at the text on the buttons too, because it stays white in both. See [dark mode](pages-and-components.md#the-usual-parts-of-a-first-app).
4. Large letters in the phone's settings.
5. With the keyboard open, if there is a text field. See [keyboard and forms](keyboard-and-forms.md).
