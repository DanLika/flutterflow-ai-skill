# Keyboard and forms

How this page was checked: the form was pushed to a test project with SDK 0.0.41+1 and filled in in Chrome (2026-12-24). The form and the example with a list were also used on an iPhone simulator and on an Android phone, with the keyboard open: the button stayed above it. It was not tried on a real iPhone. **Test your own form on a phone too.** See [run the app](run-on-your-computer.md).

## A form with a button that stays visible

```dart
app.ensurePage(
  'ContactPage',
  route: '/contact',
  body: Scaffold(
    body: Column(
      children: [
        Expanded(
          Column(
            scrollable: true,
            padding: 16,
            children: [
              Form(
                name: 'ContactForm',
                child: Container(
                  child: Column(
                    spacing: 12,
                    children: [
                      TextField(
                        name: 'EmailField',
                        label: 'Email',
                        keyboard: Keyboard.email,
                        required: true,
                        requiredMessage: 'Enter your email',
                        email: true,
                        emailMessage: 'This is not an email address',
                      ),
                      TextField(
                        name: 'PagesField',
                        label: 'Pages',
                        keyboard: Keyboard.number,
                      ),
                      TextField(
                        name: 'NoteField',
                        label: 'Note',
                        maxLines: 4,
                        maxLength: 20,
                        maxLengthMessage: 'Use 20 letters or fewer',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: 16,
          child: Button(
            'Send',
            name: 'SendButton',
            width: double.infinity,
            height: 48,
            onTap: [
              ValidateForm('ContactForm'),
              Snackbar('Sent'), // your save action goes here
            ],
          ),
        ),
      ],
    ),
  ),
);
```

Why this shape:

- When the keyboard opens, the page gets lower. The fields are in a part that scrolls, so they still fit. The button is below that part, so it moves up and stays visible.
- `ValidateForm` comes first. When a field is wrong, the message appears under it and the next actions do not run.

In our test an empty address, a wrong address and a note that was too long were refused, and nothing was sent. With the window only 420 pixels high, the button was still on the screen.

**`email: true` and `maxLength:` make a field required.** In our test these fields were not marked as required, but an empty one was refused with `Field is required`. A field without any check may stay empty. For a field that may stay empty, leave these checks out and check it yourself, as in [the next part](#a-field-that-may-stay-empty-with-a-list-on-the-same-page).

## A field that may stay empty, with a list on the same page

This page has a name, an email that may stay empty, a list and a delete button that asks first. A custom function looks at the typed text and gives back a message, or an empty text when all is good.

```dart
final guest = app.struct('Guest', {'name': string, 'email': string});
app.state('guests', listOf(guest), persisted: true);

final guestProblem = app.customFunction(
  'guestProblem',
  args: {'name': string, 'email': string},
  returns: string,
  description: 'What is wrong with the typed guest, or an empty text.',
  code: r'''
final n = (name ?? '').trim();
final e = (email ?? '').trim();
if (n.isEmpty) return 'Enter a name';
if (e.isNotEmpty && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(e)) {
  return 'This email does not look right. Fix it or leave it empty.';
}
return '';
''',
);

final typedName = WidgetState('GuestNameField', WidgetStateProperty.text);
final typedEmail = WidgetState('GuestEmailField', WidgetStateProperty.text);

app.ensurePage(
  'GuestsPage',
  route: '/guests',
  state: {'problem': string.withDefault('')},
  body: Scaffold(
    body: Column(
      children: [
        Expanded(
          Column(
            scrollable: true,
            padding: 16,
            spacing: 12,
            crossAxis: CrossAxis.start,
            children: [
              Text('Party guests', name: 'GuestsTitle', style: Styles.headlineMedium),
              TextField(name: 'GuestNameField', label: 'Name'),
              TextField(
                name: 'GuestEmailField',
                label: 'Email (optional)',
                keyboard: Keyboard.email,
              ),
              ListView(
                name: 'GuestList',
                source: AppState('guests'),
                shrinkWrap: true, // the page scrolls, not the list
                scrollPhysics: ScrollPhysics.never,
                spacing: 8,
                itemBuilder: (item) => Row(
                  children: [
                    Expanded(
                      Column(
                        crossAxis: CrossAxis.start,
                        children: [
                          Text(item['name']),
                          Text(
                            item['email'],
                            visible: Not(Equals(item['email'], '')),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      'delete',
                      name: 'DeleteGuestButton',
                      onTap: ConfirmDialog(
                        title: 'Delete this guest?',
                        message: 'You cannot get it back.',
                        confirmText: 'Delete',
                        dismissText: 'Cancel',
                        onConfirm: [
                          UpdateAppState.removeAtIndex('guests', item.index),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: 16,
          child: Column(
            spacing: 8,
            children: [
              Text(
                State('problem'),
                name: 'GuestProblemText',
                color: Colors.error,
                visible: Not(Equals(State('problem'), '')),
              ),
              Button(
                'Add guest',
                name: 'AddGuestButton',
                width: double.infinity,
                height: 48,
                onTap: [
                  SetState(
                    'problem',
                    CustomFunction(
                      guestProblem,
                      args: {'name': typedName, 'email': typedEmail},
                    ),
                  ),
                  If(
                    Equals(State('problem'), ''),
                    then: [
                      UpdateAppState.addToList(
                        'guests',
                        Struct(guest, {'name': typedName, 'email': typedEmail}),
                      ),
                      ClearTextField('GuestNameField'),
                      ClearTextField('GuestEmailField'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  ),
);
```

- The message is above the button, so it stays visible when the keyboard is open.
- FlutterFlow's own red for errors is weak on a light page: its contrast is 2.8 to 1, and small text needs at least 4.5 to 1. This line gives a darker red in light mode and a lighter one in dark mode (5.9 and 6.9): `app.themeColor('error', 0xFFB3261E, dark: 0xFFFF8A80);`. It changes the colour in the whole app, so ask first.
- **The small message under a field with `required: true` does not use that colour.** It has its own red, which is hard to read in dark mode (3.2 to 1). This gives it the colour of the theme. The normal commands have no setting for it, so this changes the field directly. In Chrome the message was then easy to read in both modes (5.9 and 6.9, 2026-12-25):

  ```dart
  app.editPage('SignUpPage', (page) {
    page.mutateNode(page.findByName('EmailField'), (node) {
      final style = node.props.textField.inputDecoration.ensureErrorTextStyle();
      style.colorValue = FFColorValue(
        inputValue: FFColor(themeColor: FFColor_ThemeColor.ERROR),
      );
    });
  });
  ```
- The list grows inside the part that scrolls. This is for a short list. For a long one, give the list its own `Expanded`, as in [lists and images](lists-and-images.md).
- The guests are saved only on this phone. For a list on two phones you need a database.

## Rules for fields

- **Give every field a `label`.** A `hint` disappears when the user types.
- **Choose the keyboard:** `Keyboard.text`, `Keyboard.number` or `Keyboard.email`. It only changes the keys. The user can still paste letters into a number field, so check the value. **For an amount such as 12,50,** the number keyboard of an iPhone may have no comma or point. After the page, in the same script, give the field the decimal keyboard with `page.update(page.findByName('AmountField'), (patch) => patch.keyboardType(KeyboardType.decimal))` inside `app.editPage`. The whole recipe is in [money and dates](money-and-dates.md). A function that checks for a whole number from 1 to 60 is in [small helpers](from-a-list-to-one-item.md#small-helpers).
- **Save what you checked.** If the check ignores spaces around a text, the text field still has them. Remove them before you save, with `trimmed` from the same page.
- **Say what is wrong and how to fix it.** "Enter your email" is better than "Invalid".
- **Passwords:** `obscureText: true`.
- **Read the typed text when the button is tapped,** with `WidgetState('EmailField', WidgetStateProperty.text)`. Do not save it with `onChanged`, because that waits 2 seconds after the last key. See [the first app](pages-and-components.md#the-usual-parts-of-a-first-app).
- **Empty the field after saving** with `ClearTextField('NoteField')`, so a second tap does not save the same text again.
- The check in the app is help for the user, not security. The database rules must check the important things too.

## When something is wrong

| You see | Look at |
|---|---|
| The keyboard covers the button | The button is inside the scrolling part or in a stack. Put it below, as above. |
| The keyboard covers the field you type in | The fields are not in a part that scrolls. |
| Yellow and black stripes in a debug build | The content is higher than the space that is left. Same cause. |
| The keyboard stays open after a tap outside | Turn on **Hide Keyboard on Tap** for the page in the FlutterFlow editor ([docs](https://docs.flutterflow.io/resources/ui/pages/properties)). The pages from our script already had it. |
| The sheet with a text field hides behind the keyboard | See [sheets and dialogs](sheets-and-dialogs.md#a-text-field-in-a-sheet). |
