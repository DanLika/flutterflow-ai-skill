# Saved data and app updates

This page shows how to keep a list on the phone, and how to change it later without losing what people have already saved. A new version of the app starts with the data that the old version left behind. Tests with an empty app never show that. The basics of app state are in [state, actions and data](state-actions-and-data.md).

## Three building blocks

| Name | What it is | Example |
|---|---|---|
| Enum | A fixed list of choices | want to read, finished |
| Data type (*struct* in a script) | Several values that belong together | a book with a title and a status |
| App state with **Persisted** on | A value or a list that is still there after a restart | all saved books |

Use an enum when the choices are fixed. Nobody can then save a misspelled choice ([docs](https://docs.flutterflow.io/resources/data-representation/enums)). Write enum names like `BookStatus` and values like `wantToRead`.

## A complete small example

```dart
final status = app.enum_('BookStatus', ['wantToRead', 'finished']);
final savedBook = app.struct('SavedBook', {'title': string, 'status': enum_(status)});
app.state('savedBooks', listOf(savedBook), persisted: true);

app.ensurePage(
  'SavedBooksPage',
  route: '/saved-books',
  body: Scaffold(
    body: Column(
      padding: 16, spacing: 12,
      children: [
        Form(
          name: 'SavedBookForm',
          child: TextField(name: 'SavedBookTitle', label: 'Book title', maxLines: 1, required: true),
        ),
        Button(
          'Add', name: 'AddSavedBookButton', width: double.infinity, height: 48,
          onTap: [
            ValidateForm('SavedBookForm'),
            UpdateAppState.addToList(
              'savedBooks',
              Struct(savedBook, {
                'title': WidgetState('SavedBookTitle', WidgetStateProperty.text),
                'status': status.value('wantToRead'),
              }),
            ),
            ClearTextField('SavedBookTitle'),
          ],
        ),
        Expanded(
          ListView(
            name: 'SavedBookList', source: AppState('savedBooks'), spacing: 12,
            itemBuilder: (item) => Row(
              spacing: 12, crossAxis: CrossAxis.center, children: [
                Expanded(Text(item['title'])),
                Text(Conditional(
                  Equals(item['status'], status.value('finished')),
                  then: 'Finished', orElse: 'Want to read',
                )),
                Button(
                  'Finish', name: 'FinishBookButton', height: 48,
                  visible: Not(Equals(item['status'], status.value('finished'))),
                  onTap: UpdateAppState.updateItemAtIndex(
                    'savedBooks', item.index,
                    Struct(savedBook, {'title': item['title'], 'status': status.value('finished')}),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  ),
);
```

- `status.value('finished')` is the choice itself. The plain text `'finished'` is not.
- **The words on the screen are separate from the saved choice.** You can change "Want to read" to "Next up" at any time, because only `wantToRead` is saved.
- The `orElse` also catches a book with no status. Plan for that: after an update, old rows can have an empty field.
- `updateItemAtIndex` replaces the whole row. Write every field in the `Struct`, also the ones that stay the same. A field you leave out becomes empty.
- `app.enum_`, `app.struct` and `app.state` are for new things. If the project already has one with the same name but other content, the script stops. Add a choice to an existing enum with `app.ensureEnumValue(ff.Enums.bookStatus, 'reading')`. To add a field to an existing data type, see [below](#add-a-field-to-a-data-type). Change an app state field in the editor.

## What an update does to saved data

The new version finds the values under their old names. The table and the note under it come from reading the code that FlutterFlow made for our test app. We also opened the app in Chrome and on an iPhone simulator with data as an older version would have left it. The copy step worked. A renamed choice, a renamed field and a damaged row behaved as described here. We did not update an app on a real phone. Check your own case with the [test below](#test-an-update).

| You change | People who already have the app |
|---|---|
| The default value of a field | Once a value was saved on their phone, they keep it. The new default reaches only new users and people whose app never saved that field |
| Add a field to a data type | Old rows stay, and the new field is empty in them |
| Add a choice to an enum | Nothing changes in the old rows |
| Rename a choice in an enum | The old name is no longer understood, so the value becomes empty |
| Rename an app state field, or a field in a data type | The app looks under the new name and finds nothing. For the user, the data is gone |
| Change the type, for example text to number | The value becomes empty, `false` or the default, without a message |
| Remove an app state field | The app no longer uses it, but the old value can stay on the phone |

**After a renamed field or choice, the next save removes the old value from all rows,** also from rows that still look fine. One tap on **Add** is enough. **A row that could not be read is lost in the same way.** If the app then saves the list again, it saves it without that row. Restoring the old version does not bring it back.

### Add a field to a data type

A new field is the safe kind of change, and a script can make it. It needs two imports:

```text
import 'package:flutterflow_ai/src/helpers/data_schema_helpers.dart'
    show addDataStructField;
import 'package:flutterflow_ai/src/helpers/data_type_helpers.dart'
    show intType;
```

```dart
app.raw((project) => addDataStructField(
  project,
  structName: 'Plant',
  fieldName: 'likes',
  type: intType, // also stringType, doubleType, boolType
  description: 'How many hearts this plant has.',
));
```

- **Then look at every action that writes a whole row.** An old button does not know the new field. When it changes a row, it writes the row without the field, and the saved value is gone. Find these places in the exported code with `grep -rn "PlantStruct(" generated_code/lib`, and add the field to each of them. Safer: change only one field with a function, as in [what is due now](money-and-dates.md#what-is-due-now-with-a-button-in-every-row). Then the other fields stay.
- **Ask what an empty value means for the old rows.** For example: does a plant without a date need water now, or not?
- The dry run does not list the new field. It can even print `Edit summary: No changes detected`. That is normal here. Tell the user about the field yourself.
- Push the field first, and use it on new pages in a second script. In the same script, a new page stops with `Field ... is not on struct ...`.
- We tried this on 2026-12-25 in Chrome. A row saved without the field was still there. An old Save button, which did not know the new field, erased its value from the row that it saved.
- Never remove or rename a field this way. See the table above.

### Examples in an empty list

Do not save examples as if the user had written them. They stay on the phone, and an update does not change them. Show a short text and an **Add** button on an empty list instead.

## Change saved data safely

The rule: **add, copy, and remove much later.** Never rename a saved field or change its type.

1. Add a new field with a new name. Leave the old one as it is.
2. When the app opens, copy the old value to the new field once. Remember that with a saved version number.
3. Let all pages use the new field.
4. Clear the old field in a later version, and remove it from the project after that. Some people skip versions, so keep the copy step for a long time.

Here the first version saved the number of pages per day as text, and the new one needs a number:

```dart
// In your own project this field already exists. Then do not declare it
// again, and write ff.AppState.pagesPerDayText instead of the plain name.
app.state('pagesPerDayText', string, persisted: true);
app.state('pagesPerDay', int_.withDefault(10), persisted: true);
app.state('savedDataVersion', int_.withDefault(1), persisted: true);

final pagesFromText = app.customFunction(
  'pagesFromText',
  args: {'oldText': string}, returns: int_,
  description: 'The old text as a number, or 10 when it is not a number.',
  code: "return int.tryParse((oldText ?? '').trim()) ?? 10;",
);

final copyOldPages = [
  If(
    Equals(AppState('savedDataVersion'), 1),
    then: [
      UpdateAppState.set(
        'pagesPerDay',
        CustomFunction(pagesFromText, args: {'oldText': AppState('pagesPerDayText')}),
      ),
      UpdateAppState.set('savedDataVersion', 2),
    ],
  ),
];
```

- Use it as the page load of the page that opens first: `onLoad: copyOldPages`, or for a page that exists, `app.editPageOnLoad(ff.Pages.homePage, copyOldPages)`. **The second form replaces every page load action that is already there.** If there are any, add the copy in the editor instead.
- **Run the same copy on every page that a link or a notification can open, and on every page that changes the new field.** Otherwise somebody sets 25 there first, and the copy later puts the old value over it.
- The version number is new, so every old phone starts with its default, 1. New users also start with 1. For them the copy finds an empty text and saves 10.
- Set the version number **last**. If the app is closed halfway, the copy runs again with the same result.
- For the next change, add a second `If` below it that goes from 2 to 3. Do not change the first one: somebody may still come from version 1.

## Test an update

A fresh install tests only new users. Do this as well, on a phone or simulator that you use for testing:

1. Install the **old** version, the one people have now.
2. Use it like a real person. Change a setting, add three rows, delete one. Close the app completely, open it again, and write down what you see.
3. Install the **new** version over it. **Do not delete the app first.** That removes the saved data.
4. Compare with your notes. Change an old row, add a new one, close the app and open it again.
5. Do a fresh install too, and look at the defaults.

- **iPhone:** in TestFlight, open the app's page and tap **Previous Builds**. The build you choose replaces the installed one ([docs](https://testflight.apple.com/)). Apple also describes [testing an update](https://developer.apple.com/library/archive/technotes/tn2285/_index.html).
- **Android with a cable:** `adb install -r new.apk` installs over the old app and keeps its data ([docs](https://developer.android.com/tools/adb)). Both files need the same signing key, and the new one must not have a lower version code ([docs](https://developer.android.com/studio/publish/versioning)).
- **Do not use `flutter install` or `flutter run` for this.** `flutter install` first removes the old app, and the saved data with it. `flutter run` does the same on Android when the new build cannot be installed over the old one.
- **Android can bring old data back.** Android may save the app's data in the user's Google account and restore it after a new install ([docs](https://developer.android.com/identity/data/autobackup)). If a "fresh" install shows old values, clear the app's storage in the phone settings.

If the test loses one row, fix it before you publish. The next steps are in [publishing](publishing-to-stores.md).

## What does not belong on the phone

FlutterFlow saves persisted fields with a package called *Shared Preferences* ([docs](https://docs.flutterflow.io/generated-code/state-management)). It is made for simple settings. On iPhone it uses a store that is not encrypted, and Apple says not to keep personal or sensitive information there ([docs](https://developer.apple.com/documentation/foundation/userdefaults)). The package itself says not to use it for critical data ([docs](https://pub.dev/packages/shared_preferences)).

| Data | Where |
|---|---|
| Theme, language, "introduction seen", a short list that may be lost | Persisted app state |
| Anything the user would be angry to lose, or wants on a second phone | A [database with rules](sign-in-and-private-data.md) |
| Passwords, card numbers, identity documents | Not in app state at all. Leave them to the [sign-in](sign-in-and-private-data.md) or [payment](payments.md) service |
| Health details, private messages, a sign-in token of your own server | Not in normal persisted fields. Ask first whether the phone must keep them |

- The app state settings have an option called **Secure Persisted Fields**. It encrypts the saved fields on the phone ([docs](https://docs.flutterflow.io/generated-code/state-management)). It does not hide a secret key that you ship inside the app. Such a key belongs on a server.
- **Choose that option before the first release.** It saves the data in another place. We do not know whether FlutterFlow moves the values people already have, so test an update before you switch it on in a published app.
- When a user signs out, clear their saved personal data with `UpdateAppState.clear(...)`. Otherwise the next person on that phone can see it.
- Keep saved lists small. Large data in app state can make the app slow ([docs](https://docs.flutterflow.io/resources/data-representation/app-state)).
