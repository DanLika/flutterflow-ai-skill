# One component in many places

This page helps you build a block once, use it on several pages, and change it later without breaking the pages that already use it. New to components? Read [a component](pages-and-components.md#a-component) and [sheets and dialogs](sheets-and-dialogs.md) first.

How this page was checked: on 2026-12-24 we used the card and the sheet in a test app in Chrome. The other rules were read in the SDK source and the FlutterFlow docs.

## When to make one

| Make a component | Leave it on the page |
|---|---|
| The same block is on two or more pages | It is there once, and the page is easy to read |
| It is the row or card of a list | Only the colour or text style is the same: use the theme |
| It is your own sheet or dialog | It needs most of the page's state to work |

First look at the ones you have: `flutterflow ai resources <project-id>`. **One component with parameters is better than three copies.** With copies, you make every fix three times. Use a parameter for what differs: a text, a yes or no, or an action. If you need many yes/no parameters, make two small components instead.

## Example: one card on two pages

On `CardShelfPage` the button opens the book. On `ShelfBookPage` the same button goes back.

```dart
final dynamic shelfBookCard = app.component(
  'ShelfBookCard',
  description: 'A book with one button. The page decides what the button does.',
  params: {
    'title': string.withDefault(''),
    'author': string.withDefault(''),
    'buttonText': string.withDefault('Open'),
    'onPressed': action,
  },
  body: Container(
    padding: 16,
    color: Colors.secondaryBackground,
    borderRadius: 12,
    child: Column(spacing: 8, crossAxis: CrossAxis.start, children: [
      Text(Param('title'), name: 'TitleText', style: Styles.titleMedium),
      Text(Param('author'), name: 'AuthorText', visible: Not(Equals(Param('author'), ''))),
      Button(
        Param('buttonText'), name: 'CardButton',
        width: double.infinity, height: 48,
        onTap: const ParamAction('onPressed'),
      ),
    ]),
  ),
);

app.ensurePage(
  'ShelfBookPage',
  route: '/shelf-book',
  params: {'title': string.withDefault('')},
  body: Scaffold(
    body: Column(padding: 16, children: [
      shelfBookCard(
        name: 'DetailCard',
        title: PageParam('title'),
        buttonText: 'Back to the shelf',
        onPressed: const NavigateBack(navigateToRootPageOnFailure: true),
      ),
    ]),
  ),
);

app.ensurePage(
  'CardShelfPage',
  route: '/card-shelf',
  body: Scaffold(
    body: Column(padding: 16, spacing: 12, children: [
      shelfBookCard(
        name: 'LighthouseCard',
        title: 'The Lighthouse',
        author: 'A. Example',
        onPressed: Navigate('ShelfBookPage', params: {'title': 'The Lighthouse'}),
      ),
    ]),
  ),
);
```

- **In a list,** use the same card: `itemBuilder: (item) => shelfBookCard(title: item['title'], ...)`.
- **Defaults.** Without `withDefault`, a parameter must be passed every time, or the script stops with `Missing required parameter(s)`. Choose a default that looks right when nobody passes anything. Here an empty author hides the line. **No default is possible** for lists, your own data types and actions. The script stops with `Default values are not supported`. Pass them each time.
- **A default is copied.** When `shelfBookCard(...)` leaves a parameter out, the script saves today's default in that place. If you change the default later, that place keeps the old one.
- **Use every parameter.** Otherwise the dry run stops with `Component parameter declared but not referenced in widget tree`.

## Let the page decide what happens

`'onPressed': action` is a callback: an action that the page gives to the component. `ParamAction('onPressed')` runs it. The card does not need to know any page, so it works everywhere.

A callback can also hand a value back: declare it with `ActionType(params: {'title': string})` and run it with `ParamAction('onPressed', args: {'title': Param('title')})`. We found no script command that reads this value on the page. In the editor it is under **Set Variable > Callback Parameters** ([docs](https://docs.flutterflow.io/resources/ui/components/callbacks)). In a list you rarely need it, because the page already knows the `item`.

## Who remembers what

| Value | Where |
|---|---|
| Only this block needs it, such as "text is unfolded" | Component state: `state:` in `app.component` |
| Other parts of the page need it, such as the chosen book | Page state. Pass it in, and change it with a callback |
| Several pages need it, or it must survive a restart | Saved app state or a database |

- Each place has its own component state, and only the component can use it ([docs](https://docs.flutterflow.io/resources/ui/components/component-lifecycle)).
- Show `Param(...)` directly. If you copy it into component state at the start, the copy gets old when the page passes a new value.
- In a list, a script uses the position of the row as its key. After you remove a row, the next one may take over its component state. Keep important values in the item, or set a [unique key](https://docs.flutterflow.io/resources/ui/components/using-components#setting-a-unique-key), such as an ID, in the editor.

## The same content on a page, in a sheet and in a dialog

They need different space around them. Put the content in one component, and make a thin frame for the sheet and another for the dialog.

```dart
final dynamic loanRules = app.component(
  'LoanRules',
  body: Text('Bring the book back within 14 days.'),
);

final loanRulesSheet = app.component(
  'LoanRulesSheet',
  body: Container(
    padding: 24,
    color: Colors.secondaryBackground,
    child: Column(spacing: 16, children: [
      loanRules(name: 'SheetRules'),
      Button(
        'Close', name: 'CloseSheetButton',
        width: double.infinity, height: 48,
        onTap: const CloseDialog(),
      ),
    ]),
  ),
);
```

On a page, use `loanRules()` alone. For the dialog, make the same frame with `margin: 24` and `borderRadius: 16`, as in [the same component as a dialog](sheets-and-dialogs.md#the-same-component-as-a-dialog). Keep the Close button out of `LoanRules`: on a page, it could close the page.

## Close first, then the next step

`CloseDialog()` closes what is on top at that moment. So use this order:

1. Save what the user typed in the sheet.
2. `CloseDialog()`.
3. `ParamAction(...)`: the page opens the next page, sheet or dialog.

With 3 before 2, `CloseDialog()` can close the new page instead. The [sheet with an answer](sheets-and-dialogs.md#your-own-sheet-that-gives-an-answer-back) shows the code. A `Snackbar` shown from inside a sheet appears behind it, where nobody sees it. Put it into the callback.

## Change a component that many pages use

**1. Find every use.** In the editor, press Cmd/Ctrl + K, search for the component and select the right arrow ([docs](https://docs.flutterflow.io/flutterflow-ui/toolbar)). An agent can run `flutterflow ai codegen refresh` and then `grep -rn "ShelfBookCardWidget(" generated_code/lib`. Write the list down, with the sheets and dialogs.

**2. Add a parameter whose default means "as before".** Use it in the same script:

```dart
app.editComponentParams(ff.Components.shelfBookCard, (params) {
  params.ensureParam('note', string.withDefault(''), optional: true);
});

final authorText = ff.Components.shelfBookCard.widgets.all.singleWhere(
  (widget) => widget.name == 'AuthorText',
);
app.editComponent(ff.Components.shelfBookCard, (card) {
  card.ensureInsertedAfter(
    authorText,
    Text(Param('note'), name: 'NoteText', visible: Not(Equals(Param('note'), ''))),
  );
});
```

Pages that pass nothing look the same. Give the note to one page with `page.setComponentParam(card, 'note', 'Ask at the desk')` inside `app.editPage`, where `card` is the widget you [found by its key](pages-and-components.md#change-an-existing-page). Do not rename or remove a parameter in the same step.

**3. Check each page on your list,** also with long text and in dark mode. Compare with a screenshot from before.

To replace three copies with one component, move one page at a time. Use `app.removeComponent` only when nothing uses the old copy: it deletes the component and does not repair the pages.

## Use it again in a later script

Do not declare it again: `app.component` stops when the name exists. `ff.Components.loanRules()` places an existing component. This generated form does not know your defaults, so pass every parameter. It also cannot take an action for a callback. For that, use the name, inside a page or an insert:

```dart
ComponentInstance.named(
  'ShelfBookCard',
  name: 'TipCard',
  arguments: {'title': 'The Lighthouse', 'onPressed': [Navigate(ff.Pages.cardShelfPage)]},
)
```

`ShowBottomSheet` and `ShowDialog.component` take only a component from the same script. To open an existing one from a new button, add the action in the editor.
