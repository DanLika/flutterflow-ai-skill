# Keyboard and forms

How this page was checked: the form was pushed to a test project with SDK 0.0.41+1 and filled in in Chrome (2026-12-24). A browser on a computer has no phone keyboard. We only made the window as low as a phone with an open keyboard. **Test your form on a real phone.**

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

**`email: true` and `maxLength:` make a field required.** In our test these fields were not marked as required, but an empty one was refused with `Field is required`. A field without any check may stay empty. For a field that may stay empty, leave these checks out, or check the length in your own custom function.

## Rules for fields

- **Give every field a `label`.** A `hint` disappears when the user types.
- **Choose the keyboard:** `Keyboard.text`, `Keyboard.number` or `Keyboard.email`. It only changes the keys. The user can still paste letters into a number field, so check the value.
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
