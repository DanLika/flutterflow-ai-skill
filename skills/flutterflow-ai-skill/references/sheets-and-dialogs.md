# Sheets and dialogs

A **dialog** is a small box in the middle of the screen. A **bottom sheet** slides up from the bottom. Both stop the user, so use them for a question or a short task, and a normal page for everything longer.

How this page was checked: these shapes were pushed to a test project with SDK 0.0.41+1, and the exported app was used in Chrome in light and dark mode (2026-12-24). It was also used on an iPhone simulator, and as a release build on an Android phone. It was not tried on a real iPhone.

| You want | Use |
|---|---|
| Tell something, one button | `ShowDialog.message` |
| Yes or no, before something that cannot be undone | `ConfirmDialog` |
| Your own design, a choice, a short form | Your own component, in a sheet or a dialog |
| "Saved", without stopping the user | `Snackbar`. From inside a sheet, [close the sheet first](silent-traps.md#a-message-is-hidden) |

## A message

```dart
Button(
  'Why?',
  height: 48,
  onTap: ShowDialog.message(
    title: 'About this list',
    message: 'It is saved on this phone only.',
    dismissText: 'OK',
  ),
)
```

## Ask before you delete

```dart
Button(
  'Clear list',
  height: 48,
  onTap: ConfirmDialog(
    title: 'Clear the list?',
    message: 'You cannot get it back.',
    confirmText: 'Clear',
    dismissText: 'Cancel',
    onConfirm: [SetState('cleared', true)],
  ),
)
```

Put the action **inside** `onConfirm`. An action after the dialog in the same list would run whatever the user answers. Use the name of the action on the button, "Clear", not "OK" or "Yes".

## Your own sheet that gives an answer back

One component, used by any button. The page decides what happens after "yes":

```dart
final removeSheet = app.component(
  'RemoveSheet',
  params: {'title': string, 'onYes': action},
  body: Container(
    padding: 24,
    color: Colors.secondaryBackground,
    child: Column(
      spacing: 16,
      children: [
        Text(Param('title'), style: Styles.titleMedium),
        Button(
          'Remove',
          name: 'YesButton',
          width: double.infinity,
          height: 48,
          onTap: [const CloseDialog(), ParamAction('onYes')],
        ),
        Button(
          'Keep',
          name: 'NoButton',
          variant: ButtonVariant.text,
          textColor: Colors.primaryText,
          width: double.infinity,
          height: 48,
          onTap: const CloseDialog(),
        ),
      ],
    ),
  ),
);

app.ensurePage(
  'BookPage',
  route: '/book',
  state: {'removed': bool_.withDefault(false)},
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      children: [
        Text('Book was removed', visible: State('removed')),
        Button(
          'Remove book',
          width: double.infinity,
          height: 48,
          onTap: ShowBottomSheet(
            removeSheet,
            params: {
              'title': 'Remove this book?',
              'onYes': [SetState('removed', true)],
            },
          ),
        ),
      ],
    ),
  ),
);
```

`CloseDialog()` closes a sheet too. It comes first, then the action of the page.

There are more ways out than the two buttons: a tap outside, swiping down and the Back button of the phone. None of them may change anything. We tested "Keep" and the tap outside, and both left the book in the list. To allow only the buttons, pass `nonDismissible: true`. Then always give the user a way to say no.

If the component already exists in the project, do not declare it again. See [change an existing page](pages-and-components.md#change-an-existing-page).

## The same component as a dialog

Make a second component like `removeSheet`, with its own name, and store it in `removeDialog`. Its outer Container is a little different, see below.

```dart
ShowDialog.component(removeDialog, params: {
  'title': 'Remove this book?',
  'onYes': [SetState('removed', true)],
})
```

**A dialog from your own component has no background.** In our test the text stood directly on the grey page and was hard to read. A sheet got a background by itself. So give the outer Container of a dialog its own colour, corners and space around it:

```dart
Container(
  margin: 24,
  padding: 24,
  color: Colors.secondaryBackground,
  borderRadius: 16,
  child: Column(children: [
    // The title and the buttons.
  ]),
)
```

With this container the dialog was a clear white card in our second test.

## A text field in a sheet

```dart
app.state('names', listOf(string), persisted: true);

final addSheet = app.component(
  'AddNameSheet',
  body: Container(
    padding: 24,
    color: Colors.secondaryBackground,
    child: Column(
      spacing: 16,
      children: [
        TextField(name: 'SheetNameField', label: 'Name'),
        Button(
          'Save',
          name: 'SaveNameButton',
          width: double.infinity,
          height: 48,
          onTap: [
            UpdateAppState.addToList(
              'names',
              WidgetState('SheetNameField', WidgetStateProperty.text),
            ),
            const CloseDialog(),
          ],
        ),
      ],
    ),
  ),
);
```

Read the field first, then close. This short example saves an empty name too. To refuse it, put the field in a `Form`, as in [keyboard and forms](keyboard-and-forms.md). In our test the new name was in the list on the page right after the sheet closed.

The exported code moves the sheet up by the height of the keyboard. We saw this on an iPhone simulator and on an Android phone. For more than two or three fields, use a page.

## The button spins while the sheet is open

FlutterFlow shows a loading circle in a button until its action is finished, and an open sheet or dialog counts as not finished. It is not an error. To switch it off for a button that already exists in the project:

```dart
page.update(openButton, (patch) => patch.buttonLoading(false));
```

For a page from the same script, use `app.editPage('BookPage', ...)` after the page, and `page.findByName('...')` with the name of the button.

After this change the button in our test kept its text while the dialog was open. The other button still showed the circle.
