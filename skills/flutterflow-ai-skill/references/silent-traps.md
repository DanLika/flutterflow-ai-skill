# It passed, but nothing happens

The dry run was fine, the push worked, and the app still does not do what you expected. This page starts with what you see on the screen and gives the cause, the fix and a quick check.

For errors in the terminal, see [troubleshooting and limits](troubleshooting-and-limits.md). For problems while you change a project, see [lessons from real use](lessons-from-real-use.md).

How this page was checked: on 2026-12-24 we saw the grey page and the empty row in a test app in Chrome, and read the search delay in its exported code. We also pressed an invisible button, and lost a message behind a bottom sheet. The rest comes from the FlutterFlow and Flutter documentation and from the source of the SDK. Where a fact has no public source, it says "from experience". The code examples passed a dry run.

## First: is the change in the app at all?

1. Read the page from the server: `flutterflow ai inspect <project-id> --page ShopPage`. If the new value is not there, look at the script. The usual reason is `app.ensurePage` for a page that already exists: it [skips the page without an error](pages-and-components.md#a-page).
2. If the value is there, run a new export or start the preview again. The app on your phone may be an older one.
3. If both are right, find what you see in this table.

| You see | Go to |
|---|---|
| A grey page, an empty place, or a part is missing | [Nothing appears](#nothing-appears) |
| A tap does nothing, or something reacts where nothing is | [A tap does the wrong thing](#a-tap-does-the-wrong-thing) |
| The right thing, but late, or only after you reopen the page | [It reacts late](#it-reacts-late) |
| No message | [A message is hidden](#a-message-is-hidden) |
| The old size, the old text or the old start value | [A setting is ignored](#a-setting-is-ignored) |

## Nothing appears

### The whole page is grey

A `Text` shows a page state that has no value yet. In our test, `'note': string` and `Text(State('note'))` passed the dry run and the build. In the finished app the whole page was grey, without any message. Give the state a start value:

```dart
app.ensurePage(
  'NotePage',
  route: '/note',
  state: {'note': string.withDefault('')},
  body: Scaffold(body: Text(State('note'))),
);
```

A finished app shows grey for every part that could not be drawn, so there can be other causes too.

**Check:** [run the app on your own computer](run-on-your-computer.md) without `--release`. Then you see a red text instead of grey, and it names the problem.

### A full-width box in a Row

`width: double.infinity` means "as wide as you allow". A Row first asks its normal children how wide they want to be, without any limit ([docs](https://api.flutter.dev/flutter/widgets/Row-class.html)). "Endless" is not a size that can be drawn. The dry run accepts it. In our test, the box lost its colour and the text after it disappeared from the screen.

Use `Expanded` in a Row. It means "take the width that is left":

```dart
final priceRow = Row(
  name: 'PriceRow',
  spacing: 12,
  children: [
    Expanded(
      Container(
        padding: 12,
        color: Colors.secondaryBackground,
        child: Text('Blue mug'),
      ),
    ),
    Text('12 euros'),
  ],
);
```

**Check:** search your script for `double.infinity`. Directly inside a Row it is wrong. Inside a normal Column it is fine. `double.infinity` as a height has the same problem directly inside a Column.

### A Container with a colour and nothing in it

A Container without a child and without a size has nothing that tells it how big to be. In a Column it gets no limit for its height, so it becomes as small as possible: zero ([docs](https://api.flutter.dev/flutter/widgets/Container-class.html)). For a coloured block, give it a `height:`. For empty space between widgets, use `spacing:` on the Column.

**Check:** give it `height: 40` for a moment. If it appears, the size was the problem.

## A tap does the wrong thing

### The form says no, but nobody sees it

`ValidateForm` stops the next actions when a field is wrong. The message is under that field. In a long form, the field can be far above the part that you see, so the button seems dead. Add a line near the button that says what to do, as in [keyboard and forms](keyboard-and-forms.md#a-field-that-may-stay-empty-with-a-list-on-the-same-page).

**Check:** press the button with an empty form, then scroll up.

### A button with `opacity: 0` can still be pressed

`opacity: 0` makes a widget invisible, but it keeps its place and still takes taps ([docs](https://api.flutter.dev/flutter/widgets/Opacity-class.html)). Somebody can press "Delete" without seeing it. Use `visible: State('hasCoupon')` to hide something. Then it is not on the page and cannot be tapped.

**Check:** tap the empty place where the hidden button would be. Nothing may happen.

### Something lies on top of the button

In a Stack, the last child is on top. A Container with a colour takes the tap, even when the colour is fully transparent. The button below looks normal and does nothing. Put the button last in the Stack, or make the upper box only as big as it needs to be.

**Check:** remove the upper box for a moment, in the editor or in a test copy.

### A button that sticks out of its box

A widget can be drawn outside its parent, for example a wide Help button that was moved partly below its box. The part outside does not take taps, because Flutter first asks the parent whether the finger is inside it ([docs](https://api.flutter.dev/flutter/widgets/Stack/clipBehavior.html)). Make the parent bigger, so the whole button is inside.

**Check:** make the parent bigger for a moment and tap again. If the whole button works now, this was the cause.

## It reacts late

### Typing changes something after two seconds

The `onChanged` of a text field waits about two seconds after the last key. A button that is tapped sooner uses the old text. For a button, [read the field itself](keyboard-and-forms.md#rules-for-fields).

For a search, make the time shorter. In the editor, the setting is **Update Delay (ms)** of the text field, which belongs to **Update Page On Text Change** ([docs](https://docs.flutterflow.io/resources/forms/textfield#update-page-on-change)). A script has no normal setting for it, but a raw change can set it. This script is for the [search page](tabs-intro-and-search.md#search-in-a-list) after it was pushed:

```dart
app.editPage(ff.Pages.nameSearchPage, (page) {
  page.mutateNode(page.findByKey('SEARCH_FIELD_KEY'), (node) {
    node.props.textField.debounceTimeValue = FFDoubleValue(inputValue: 300);
  });
});
```

Take the key of the field from `inspect`. In the script that makes the page, put the same change after the page, with `app.editPage('NameSearchPage', ...)` and `page.findByName(...)` with the name of the field. Then you do not need a second push. In our exported app, a field without the setting waited 2000 milliseconds before `onChanged`, and the field with it waited 300. The FlutterFlow docs describe the setting only for redrawing the page, and say not to rely on it to delay API calls. If the search costs money or reads a database, use `onSubmitted` with `maxLines: 1`. It runs when the user presses the search or done key.

**Check:** type one letter and count.

### The value is new, but the page shows the old one

The action **Update App State** has a setting **Update Type**. With **No Rebuild**, the value changes and the page is not drawn again ([docs](https://docs.flutterflow.io/generated-code/ff-app-state#no-rebuild)). The same can happen when custom code changes a value.

Choose a rebuild in the editor, or add `const Rebuild()` after the action. In a component, `const Rebuild(scope: RebuildScope.containingPage)` draws the whole page again ([docs](https://docs.flutterflow.io/concepts/state-management#rebuild-action)).

**Check:** leave the page and come back. If the value is right then, it was saved, and only the drawing was missing.

### A list keeps old rows

A query can run once (**Single Time Query**) or keep its answer (**query cache**). Then a new row does not appear by itself ([docs](https://docs.flutterflow.io/resources/backend-query#backend-query-caching)).

After saving, run `RefreshDatabaseRequest('OrderList')` with the `name:` of the list that uses `singleTimeQuery: true`. We tried it in Chrome with a local copy of Firestore (2026-12-25): the new row appeared only after this action. For a cached query, first use `ClearQueryCache` with the name from the cache settings.

**Check:** close the app completely and open it again. If the row is there now, the list was old.

### A hidden part still loads

`visible:` decides what is drawn. A query on the page itself runs also when the only list that uses it is hidden. A list hidden with `opacity: 0` is built and loads as well. Both cost time, and reads in a paid database.

Put the query on the list that needs it, and hide that list with `visible:`. In our exported code, the whole list with its query then stands behind an `if`, so it does not load until it is shown (2026-12-25).

**Check:** look at the number of reads in the database console, with the part hidden and with it shown.

## A message is hidden

### A snackbar from inside a sheet

A snackbar belongs to the page. A bottom sheet lies on top of the page, so the message appears behind it and can be gone before the sheet closes. In our test it could not be seen at all.

Close the sheet first. Then let the page show the message. Build it like [the sheet that gives an answer back](sheets-and-dialogs.md#your-own-sheet-that-gives-an-answer-back):

- in the sheet: `onTap: [const CloseDialog(), ParamAction('onSaved')]`
- on the page, in the `params:` of `ShowBottomSheet`: `'onSaved': [Snackbar('Note saved')]`

If the sheet must stay open, for example because a name is missing, show a text inside the sheet instead.

**Check:** drag the sheet down right after the tap. If the message is behind it, you see it. A message can also be there but [hard to read](state-actions-and-data.md#actions).

## A setting is ignored

### A new start value for something that is saved

With `persisted: true`, the phone keeps the last value. The start value is only for a phone that has not saved anything yet. So after you change it, new users get the new value, and you still see the old one.

**Check:** open the app in a private browser window, or clear the storage of the app in the settings of an Android phone. For real users, do not count on the new start value. A field with a new name, or an action that sets the value, replaces what the user chose. To keep it, [copy the old value first](saved-data-and-updates.md#change-saved-data-safely).

### A small box fills the big one

A box with a fixed size can force its child to the same size. Flutter then ignores the size of the child, because nobody said where in the big box the small one should be ([docs](https://docs.flutter.dev/ui/layout/constraints)). Give the outer box an `alignment:`:

```dart
final badge = Container(
  name: 'BadgeBox',
  width: 120,
  height: 120,
  color: Colors.secondaryBackground,
  alignment: Alignment.center,
  child: Container(
    name: 'BadgeDot',
    width: 40,
    height: 40,
    color: Colors.primary,
    borderRadius: 20,
  ),
);
```

**Check:** give both boxes different colours. If you see only the inner colour, the inner box fills the outer one.

### A text field keeps the old text

**Initial Value** is what the field contains when it is made. When the value behind it changes later, the field keeps its text (from experience, not tested again). Change it with an action: `SetFormField('NameField', State('name'))`. The `TextField` of a script has no start value. Fill it with the same action in the `onLoad:` of the page.

**Check:** close the page and open it again. If the new text is there, this is the cause.

## Still nothing?

Change one thing at a time. Take away half of the page in a test copy and look again. The half that brings the problem back contains the cause. Then [run the app on your own computer](run-on-your-computer.md): the terminal often shows a message that the screen does not.
