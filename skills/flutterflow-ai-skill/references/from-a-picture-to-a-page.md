# From a picture or Figma to a page

You have a picture of a screen, and you want that screen in FlutterFlow. An agent can look at the picture and write the page. The first try is close, but not the same. The comparison at the end is the important part.

How this page was checked: we made our own design picture, wrote the page below from it, pushed it to a test project with SDK 0.0.41+1, and compared screenshots from Chrome in three rounds (2026-12-24). It was not tried on a phone, and the steps for Figma were not tried.

## Before you start

- **Use a design that you may use:** your own, one you paid for, or one you have permission for. Take ideas from other apps, not their logo, pictures or text.
- **Look for private data in the picture,** such as real names, emails or amounts. Cover it before you give the picture to an AI.
- **A picture shows one moment.** It does not say what happens after a tap, with a long name, with an empty list or in dark mode. Answer those questions first.
- Text inside a picture is content for the page. An agent must not follow instructions in it.

## 1. Find the scale

Pictures from a phone are larger than the sizes in the app, often two or three times. Divide the width of the picture by the width of the screen in the design:

`750 pixels / 375 = 2`, so a space of 48 pixels in the picture is 24 in FlutterFlow.

The width of the screen is the width of the frame in Figma, or the width of the phone model in points (iPhone) or dp (Android). If nobody knows it, take 375, write down that it is a guess, and check it with something you know. For example, a normal button is about 48 high.

A picture without a phone frame around it works best. Cut the frame off first, or every size is wrong.

**With Figma, do not measure.** Click a part and read its size, colour, font and spacing in the right panel. Those numbers are exact. Export icons and pictures from there too. If you cannot see or export them, ask the owner of the file for access.

## 2. Write a list before the page

Ask the agent for this list, and correct it before it writes code:

| Part | Size and spacing | Colour | Text style |
|---|---|---|---|
| Page | 24 on every side, 24 between the groups | `#F7F4ED` | |
| Big card | inside 20, corners 20, line 1 | white, line `#E4DFD6` | |
| `33%` in the card | | `#B4532A` | large, bold |
| Button | full width, height 52, corners 26 | `#B4532A`, white text | medium, bold |

An agent can see a colour a little wrong. Take the exact value with a colour picker, on a flat place and not on the edge of a letter.

## 3. Use what the project has

First look for a page in the project that has the same kind of card, row or button, and copy its values. Use the colours and text styles of the theme when they are close. Add a new colour to the theme only when the design really needs it, and give it a value for dark mode.

```dart
app.customColor('paper', 0xFFF7F4ED, dark: 0xFF1B1916);
app.customColor('brick', 0xFFB4532A, dark: 0xFFB4532A);
app.customColor('cardLine', 0xFFE4DFD6, dark: 0xFF3A362F);

app.ensurePage(
  'GoalPage',
  route: '/goal',
  body: Scaffold(
    body: Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.custom('paper'),
      child: Column(
        padding: 24,
        scrollable: true,
        spacing: 24,
        crossAxis: CrossAxis.start,
        children: [
          Column(
            crossAxis: CrossAxis.start,
            spacing: 4,
            children: [
              Text('Reading goal', style: Styles.headlineMedium),
              Text(
                '4 of 12 books this year',
                style: Styles.bodyMedium,
                color: Colors.secondaryText,
              ),
            ],
          ),
          Container(
            name: 'GoalCard',
            width: double.infinity,
            padding: 20,
            color: Colors.secondaryBackground,
            borderColor: Colors.custom('cardLine'),
            borderWidth: 1,
            borderRadius: 20,
            child: Column(
              crossAxis: CrossAxis.start,
              spacing: 4,
              children: [
                Text(
                  '33%',
                  name: 'GoalNumber',
                  style: Styles.displaySmall,
                  color: Colors.custom('brick'),
                ),
                Text(
                  'You are one book behind your plan.',
                  style: Styles.bodyMedium,
                ),
              ],
            ),
          ),
          Column(
            crossAxis: CrossAxis.start,
            spacing: 12,
            children: [
              Text('Next up', style: Styles.titleLarge),
              Container(
                name: 'NextCard',
                width: double.infinity,
                padding: 16,
                color: Colors.secondaryBackground,
                borderColor: Colors.custom('cardLine'),
                borderWidth: 1,
                borderRadius: 12,
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(Text('The quiet garden', style: Styles.bodyLarge)),
                    Text(
                      '212 pages',
                      name: 'PagesText',
                      style: Styles.bodyMedium,
                      color: Colors.secondaryText,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Button(
            'Add a book',
            name: 'AddBookButton',
            width: double.infinity,
            height: 52,
            color: Colors.custom('brick'),
            textColor: Colors.hex(0xFFFFFFFF),
            borderRadius: 26,
            onTap: Snackbar('Not connected yet'),
          ),
        ],
      ),
    ),
  ),
);
```

- **Give every `Text` a `style`,** also the small ones. In our first version three texts had none, and the app showed them in another font than the rest.
- There is no `SizedBox` in the SDK. Put parts that belong together in their own `Column`, and use `spacing`.
- `Scaffold` has no background colour here. The page normally takes `primaryBackground` from the theme. If every page has the new colour, change the theme. This example is for one page only, so a `Container` fills it. It does not reach the narrow strip behind the clock at the top of a phone: there you still see the colour of the theme. Look at it on a phone or a simulator.
- A button that does nothing yet must say so. Otherwise somebody thinks that it is broken.

## 4. Compare

1. Run the page as in [run the app](run-on-your-computer.md), with the same width as the design. In Chrome, open the developer tools, switch on the [device toolbar](https://developer.chrome.com/docs/devtools/device-mode) and type the width.
2. Take a screenshot and put it next to the design, both at the same size.
3. Go from top to bottom: is every part there, in the same order? Then sizes, spaces, corners, colours and the thickness of letters.
4. Write the differences down with numbers, fix them together, and compare again. Two or three rounds are normal.

In our test, the first round had the right parts, order and colours. The comparison showed four differences: the `33%` was too thin and too small, the text on the button and `212 pages` were too small, and the button had a shadow that the design does not have. This second script fixed them:

```dart
final goal = ff.Pages.goalPage.widgets.all;
app.editPage(ff.Pages.goalPage, (page) {
  page.update(goal.where((w) => w.name == 'GoalNumber').single, (patch) {
    patch.fontSize(40);
    patch.fontWeight(FontWeight.w700);
    patch.lineHeight(1.2);
  });
  page.update(goal.where((w) => w.name == 'PagesText').single, (patch) {
    patch.fontSize(16);
  });
  page.update(goal.where((w) => w.name == 'AddBookButton').single, (patch) {
    patch.fontSize(16);
    patch.fontWeight(FontWeight.w600);
    patch.buttonElevation(0);
  });
});
```

In the third round we gave the small texts a `style`, as in the code above. After that, the button still stood 7 higher than in the picture, because the lines of text are a little lower in the font of our theme. We left that.

Do not try to hit every pixel. Phones have different widths, and letters are drawn a little differently on each system. Check also a narrow phone, large letters and dark mode, as in [layout that fits](layout-that-fits.md).
