# Ready-made widgets

Dropdowns, date pickers, grids and other parts that FlutterFlow already has. Look here before you build one yourself.

How this page was checked: on 2026-12-24 we put all these widgets on one page of a test app and used it in Chrome, 375 and 320 points wide. We tapped the calendar, the grid, the carousel and the expandable, and only looked at the rest. The editor steps come from the documentation. Not tested on a phone.

| I want ... | Use | Read its value with |
|---|---|---|
| one choice from a list | `Dropdown` (or `RadioGroup` for two to four choices) | `value`, a text |
| a date | `Calendar`, a month that stays open | `value`, a `dateTime` |
| a date or a time after a tap | [the editor](#date-and-time) | the result of the action |
| products side by side | `GridView` | `item` inside a cell |
| a few cards to swipe through | `Carousel` | `currentIndex`, a number from 0 |
| a long text that opens with a tap | `Expandable` | cannot be read |
| a small number on an icon | `Badge` | read the list you count |
| a thin line | `Divider` | no value |
| to show how much is done | `ProgressBar.linear`, `ProgressBar.circular` | read the data you gave it |
| stars | `RatingBar` | `value`, a decimal number |
| on or off | `SwitchListTile`, `CheckboxListTile`, `Toggle`, `Checkbox` | `value`, true or false |

`value` means `WidgetState('GenreDropdown', WidgetStateProperty.value)`, with the `name:` of your widget. `currentIndex` works the same way. Inside `onChanged`, use `const WidgetValue()`. For a text field, `value` gives an error. Use `text` instead: `WidgetState('NameField', WidgetStateProperty.text)`.

[Some options exist only in the editor](#only-in-the-editor). The snippets below make single parts. [The last one](#put-them-on-a-page) declares their data and puts them on a page.

## Dropdown

```dart
final genreDropdown = Dropdown(
  name: 'GenreDropdown', label: 'Genre', hint: 'Choose a genre',
  options: ['Novel', 'Crime', 'Science', 'Travel', 'Poetry'],
  onChanged: SetState('genre', const WidgetValue()),
);
```

- **A start value must be one of the options, letter for letter** ([docs](https://docs.flutterflow.io/resources/forms/dropdown)). `value: 'novel'` does not match `'Novel'`. Leave `value` out to show the hint. The script takes only fixed options, not a list from your data. To show a saved choice when a page opens, give `value:` a custom function that returns it, or `null` for a new item. See [money and dates](money-and-dates.md#add-change-and-delete).
- `required: true` needs a `Form` around it and `ValidateForm`. See [keyboard and forms](keyboard-and-forms.md).

## Date and time

A calendar that stays open on the page:

```dart
final visitCalendar = Calendar(name: 'VisitCalendar', color: Colors.primary);
final dayButton = Button(
  'Use this day',
  name: 'UseDayButton', width: double.infinity, height: 48,
  onTap: SetState('visitDay', WidgetState('VisitCalendar', WidgetStateProperty.value)),
);
final dayText = Text(DateFormat(State('visitDay'), 'd MMM y'), name: 'VisitDayText');
```

**Give it a `color`.** That is the colour of the chosen day. Without it, our test app showed a white number on a light background. With a colour, the day was easy to read. Read the calendar inside an action, as this button does. A `Text` cannot read it directly. The dry run stops with `Cannot access state variable from this context`.

**Add a picker that opens after a tap in the editor,** with the action **Date/Time Picker** on a button, and choose its colours there ([docs](https://docs.flutterflow.io/resources/forms/date-time-picker)). A script can make this action too (`DatePicker`), but the normal command has no setting for the colours. In our export they were all transparent, so nobody could read the picker.

- **Try Cancel twice: before and after a day was chosen.** The next actions still run. In the code that FlutterFlow made for us, the value stays empty the first time, and later Cancel sets it to **today**. Show the chosen day on the page, so the user sees what will be saved.

## Grid

For products or covers. For text, a [list](lists-and-images.md) is easier to read.

```dart
final shopGrid = GridView(
  name: 'ShopGrid',
  source: AppState('shopItems'),
  columns: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.9,
  scrollPhysics: ScrollPhysics.never,
  itemBuilder: (item) => Column(
    spacing: 8, crossAxis: CrossAxis.start,
    children: [
      Expanded(Text(item, maxLines: 3, overflow: TextOverflow.ellipsis)),
      Button(
        'Add',
        name: 'AddToCartButton', width: double.infinity, height: 48,
        onTap: UpdateAppState.addToList('cart', item),
      ),
    ],
  ),
);
```

- **`childAspectRatio` is width divided by height.** A cell does not grow with its text. A smaller number makes it higher. Check with large text on a small phone.
- **`ScrollPhysics.never` is for a short grid inside a page that scrolls,** as here. If the grid is the main part of the page, leave that line out and put the grid in an `Expanded`.

## Carousel

For three to five tips or offers. Do not hide anything important on the last card.

```dart
final tips = Carousel(
  name: 'TipsCarousel', height: 160, initialPage: 0, infiniteScroll: false,
  children: [Text('Read ten pages a day.'), Text('Keep a book in your bag.')],
);
final nextTip = Button(
  'Next tip',
  name: 'NextTipButton', width: double.infinity, height: 48,
  onTap: CarouselControl.next('TipsCarousel'),
);
```

- **Write `initialPage: 0`.** The SDK's own start value is 1, and that is the second card. Also set the height. Without it the SDK uses 200, whatever is inside.

## Expandable section, badge and divider

```dart
final delivery = Expandable(
  name: 'DeliveryInfo',
  header: Text('Delivery', style: Styles.titleMedium),
  collapsed: Text('Two to four days'),
  expanded: Text('We send every order within one day. The post needs two to four days.'),
);
final cartIcon = Badge(
  name: 'CartBadge',
  content: Interpolate('{count}', {'count': Count(AppState('cart'))}),
  child: IconButton('shopping_cart', name: 'CartButton', onTap: Snackbar('Your cart')),
);
final line = Divider(name: 'CartLine');
```

- **An expandable needs all three parts.** `collapsed` is the text under the header while it is closed. `initiallyExpanded: true` opens it at the start. Do not put an error or a required field in it. Nobody sees it while the section is closed.
- **An expandable made by a script has a fixed height of 200.** So there is an empty space under a short text, and a long text does not fit. The normal script commands cannot change this. Open the widget in the editor, remove its height or set another one, and look at it open and closed.
- **`visible:` on a `Badge` hides the icon too.** To hide only the 0, set **Show Badge** from a variable in the editor ([docs](https://docs.flutterflow.io/resources/ui/widgets/built-in-widgets/badge)). Without `content`, the badge is a small dot.
- `Divider` takes no colour or thickness when you make it. Set them in the editor. For space without a line, use `spacing`.

## Progress, stars, on and off

```dart
final partDone = app.customFunction(
  'partDone',
  args: {'done': listOf(string), 'all': listOf(string)},
  returns: double_,
  description: 'How much is done, from 0 to 1.',
  code: '''
final total = all?.length ?? 0;
if (total == 0) return 0.0;
return ((done?.length ?? 0) / total).clamp(0.0, 1.0).toDouble();
''',
);
final progress = ProgressBar.linear(
  name: 'ReadingProgress', thickness: 8,
  value: CustomFunction(
    partDone,
    args: {'done': AppState('finishedBooks'), 'all': AppState('allBooks')},
  ),
);
final stars = RatingBar(
  name: 'BookRating', size: 40,
  onChanged: SetState('rating', const WidgetValue()),
);
final reminder = SwitchListTile(
  name: 'ReminderSwitch', title: 'Remind me',
  value: AppState('remindMe'),
  onChanged: UpdateAppState.set('remindMe', const WidgetValue()),
);
```

- **Progress goes from 0 to 1, not to 100.** A value above 1 is an error in the running app, so the function never returns more. **Do not use `Count(..., divisor: ...)` for this.** The dry run accepts it, but with SDK 0.0.41+1 the exported code had an error and the app could not be built. Write the numbers beside the bar too, such as "3 of 12".
- **A rating is not saved in your data by itself** ([docs](https://docs.flutterflow.io/resources/ui/widgets/built-in-widgets/ratingbar)). To only show stars, use `allowInteraction: false`. Then `WidgetState` cannot read it. In a row of a list, the dry run refuses stars that people can tap. Show them there with `allowInteraction: false`, and let people change the rating on the [page of that item](from-a-list-to-one-item.md).
- **The plain switch is called `Toggle`.** In the SDK, `Switch` is an action that chooses between several cases.
- For a checkbox in a list, read [this warning](pages-and-components.md#layout-that-does-not-break) first.

## Put them on a page

```dart
for (final list in ['shopItems', 'cart', 'allBooks', 'finishedBooks']) {
  app.state(list, listOf(string), persisted: true);
}
app.state('remindMe', bool_.withDefault(false), persisted: true);
app.ensurePage(
  'ReadyMadePage',
  route: '/ready-made',
  state: {'genre': string, 'visitDay': dateTime, 'rating': double_},
  body: Scaffold(
    body: Column(
      scrollable: true, padding: 16, spacing: 16, crossAxis: CrossAxis.start,
      children: [
        genreDropdown, visitCalendar, dayButton, dayText, stars, reminder, progress, line,
        cartIcon, shopGrid, tips, nextTip, delivery,
      ],
    ),
  ),
);
```

The lists start empty, so the grid shows nothing until you add items. Also plan [a text for the empty list](lists-and-images.md#four-states-of-every-list).

## Only in the editor

The normal commands of SDK 0.0.41+1 cannot make these. Let the script make the page, then add them in FlutterFlow.

- **Dropdown:** search in the options, more than one choice, a label that differs from the saved value.
- **Several choices:** `CheckboxGroup`, and `ChoiceChips` with more than one chip. The SDK's `Chip` is one single chip.
- **Date:** the iOS-style picker, and a date range in a calendar.
- **Carousel with one card for each item of a list:** the tab **Generate Dynamic Children**.
- **Cells of different heights:** `StaggeredView`. **Cards to swipe away:** `SwipeableStack`.
