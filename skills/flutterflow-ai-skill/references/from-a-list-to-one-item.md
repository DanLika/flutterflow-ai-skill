# From a list to one item: open, change, delete

With this page you can build a list where a tap opens one item on its own page. There the user can change it or delete it. The data stays on the phone. The example is a list of plants.

How this page was checked: on 2026-12-25 we used these two pages in a test app in Chrome, 390 points wide. We tried empty and wrong values, added three plants, searched, changed one, cancelled a delete, deleted one, and opened the app again. Only the right plant changed each time. We then tried the main steps on an iPhone simulator too, also with the keyboard open and after closing the app. Not tested on a real phone.

## Give every item an ID

**Do not find an item by its place in the list.** The first row of a filtered or sorted list is often not the first item in the saved list. Then the app changes or deletes the wrong one, and the dry run cannot see that. Give every item a number that never changes, pass that number to the page, and find the item by it.

```dart
final plant = app.struct('Plant', {'id': int_, 'name': string, 'days': int_});
app.state('plants', listOf(plant), persisted: true);

final nextPlantId = app.customFunction(
  'nextPlantId',
  args: {'plants': listOf(plant)},
  returns: int_,
  code: '''
var highest = 0;
for (final p in [...?plants]) {
  if (p.id > highest) highest = p.id;
}
return highest + 1;
''',
);

final plantIndex = app.customFunction(
  'plantIndex',
  args: {'plants': listOf(plant), 'plantId': int_},
  returns: int_,
  code: 'return (plants ?? []).indexWhere((p) => p.id == plantId);',
);
```

`plantIndex` gives the place of the plant at this moment, or -1 when it is gone.

After you delete the newest plant, the next new one gets its number again. That is fine here, because nothing else remembers the number. If another list in your app stores plant IDs, keep the highest number in its own saved app state field and only count up.

Does your list already have saved items without an ID? They all get the ID 0. Read [saved data and updates](saved-data-and-updates.md) before you add one.

## Small helpers

```dart
final matchingPlants = app.customFunction(
  'matchingPlants',
  args: {'plants': listOf(plant), 'typed': string},
  returns: listOf(plant),
  code: '''
final t = (typed ?? '').trim().toLowerCase();
return (plants ?? []).where((p) => p.name.toLowerCase().contains(t)).toList();
''',
);

final plantName = app.customFunction(
  'plantName',
  args: {'plants': listOf(plant), 'plantId': int_},
  returns: string,
  code: '''
for (final p in [...?plants]) {
  if (p.id == plantId) return p.name;
}
return '';
''',
);

final plantDays = app.customFunction(
  'plantDays',
  args: {'plants': listOf(plant), 'plantId': int_},
  returns: string,
  code: r'''
for (final p in [...?plants]) {
  if (p.id == plantId) return '${p.days}';
}
return '';
''',
);

final daysText = app.customFunction(
  'daysText',
  args: {'days': int_},
  returns: string,
  code: r"return 'Every ${days ?? 0} days';",
);

final trimmed = app.customFunction(
  'trimmed',
  args: {'typed': string},
  returns: string,
  code: "return (typed ?? '').trim();",
);

final toNumber = app.customFunction(
  'toNumber',
  args: {'typed': string},
  returns: int_,
  code: "return int.tryParse((typed ?? '').trim()) ?? 0;",
);

final plantProblem = app.customFunction(
  'plantProblem',
  args: {'name': string, 'days': string},
  returns: string,
  code: '''
if ((name ?? '').trim().isEmpty) return 'Enter a name.';
final d = int.tryParse((days ?? '').trim());
if (d == null || d < 1 || d > 60) return 'Enter a whole number from 1 to 60.';
return '';
''',
);
```

- A text field always gives text. `toNumber` makes a number of it before you save, and `plantProblem` checks first that it is one, from 1 to 60.
- The check ignores spaces around the name, so save the name without them too, with `trimmed`.

## The list

```dart
app.ensurePage(
  'PlantsPage',
  route: '/plants',
  state: {'typed': string.withDefault('')},
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      children: [
        TextField(
          name: 'PlantSearchField',
          label: 'Search',
          maxLines: 1,
          onChanged: SetState('typed', const TextValue()),
        ),
        Expanded(
          ListView(
            name: 'PlantList',
            source: CustomFunction(matchingPlants, args: {
              'plants': AppState('plants'),
              'typed': State('typed'),
            }),
            spacing: 8,
            itemBuilder: (item) => Container(
              name: 'PlantRow',
              width: double.infinity,
              padding: 16,
              color: Colors.secondaryBackground,
              borderRadius: 12,
              onTap: Navigate('PlantPage', params: {'plantId': item['id']}),
              child: Column(
                spacing: 4,
                crossAxis: CrossAxis.start,
                children: [
                  Text(item['name'], style: Styles.titleMedium),
                  Text(CustomFunction(daysText, args: {'days': item['days']})),
                ],
              ),
            ),
          ),
        ),
        Button(
          'Add a plant',
          name: 'AddPlantButton',
          width: double.infinity,
          height: 48,
          onTap: Navigate('PlantPage', params: {'plantId': 0}),
        ),
      ],
    ),
  ),
);
```

- **`onTap:` on the `Container` makes the whole row a button.** A button inside such a row is shown in [what is due now](money-and-dates.md#what-is-due-now-with-a-button-in-every-row).
- The search starts about two seconds after the last letter. To make it faster, see [the delay](silent-traps.md#typing-changes-something-after-two-seconds).

## One page to add, change and delete

The page gets the ID. With 0 it adds a new plant.

```dart
final thisPlant = {
  'plants': AppState('plants'),
  'plantId': PageParam('plantId'),
};
final typedName = WidgetState('PlantNameField', WidgetStateProperty.text);
final typedDays = WidgetState('PlantDaysField', WidgetStateProperty.text);
final thisIndex = CustomFunction(plantIndex, args: thisPlant);

app.ensurePage(
  'PlantPage',
  route: '/plant',
  params: {'plantId': int_.withDefault(0)},
  state: {'problem': string.withDefault('')},
  onLoad: [
    SetFormField('PlantNameField', CustomFunction(plantName, args: thisPlant)),
    SetFormField('PlantDaysField', CustomFunction(plantDays, args: thisPlant)),
  ],
  body: Scaffold(
    appBar: AppBar(title: 'Plant'),
    body: Column(
      scrollable: true,
      padding: 16,
      spacing: 12,
      crossAxis: CrossAxis.start,
      children: [
        TextField(name: 'PlantNameField', label: 'Name', maxLines: 1),
        TextField(
          name: 'PlantDaysField',
          label: 'Water every ... days (1 to 60)',
          keyboard: Keyboard.number,
          maxLines: 1,
        ),
        Text(
          State('problem'),
          name: 'PlantProblemText',
          color: Colors.error,
          visible: Not(Equals(State('problem'), '')),
        ),
        Button(
          'Save',
          name: 'SavePlantButton',
          width: double.infinity,
          height: 48,
          onTap: [
            SetState(
              'problem',
              CustomFunction(
                plantProblem,
                args: {'name': typedName, 'days': typedDays},
              ),
            ),
            If(
              Equals(State('problem'), ''),
              then: [
                If(
                  Equals(PageParam('plantId'), 0),
                  then: [
                    UpdateAppState.addToList(
                      'plants',
                      Struct(plant, {
                        'id': CustomFunction(
                          nextPlantId,
                          args: {'plants': AppState('plants')},
                        ),
                        'name': CustomFunction(
                          trimmed,
                          args: {'typed': typedName},
                        ),
                        'days': CustomFunction(
                          toNumber,
                          args: {'typed': typedDays},
                        ),
                      }),
                    ),
                    const NavigateBack(navigateToRootPageOnFailure: true),
                  ],
                  orElse: [
                    If(
                      Not(Equals(thisIndex, -1)),
                      then: [
                        UpdateAppState.updateItemAtIndex(
                          'plants',
                          thisIndex,
                          Struct(plant, {
                            'id': PageParam('plantId'),
                            'name': CustomFunction(
                              trimmed,
                              args: {'typed': typedName},
                            ),
                            'days': CustomFunction(
                              toNumber,
                              args: {'typed': typedDays},
                            ),
                          }),
                        ),
                        const NavigateBack(navigateToRootPageOnFailure: true),
                      ],
                      orElse: [
                        SetState('problem', 'This plant was already deleted.'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        Button(
          'Delete',
          name: 'DeletePlantButton',
          width: double.infinity,
          height: 48,
          variant: ButtonVariant.outlined,
          textColor: Colors.primaryText,
          visible: Not(Equals(PageParam('plantId'), 0)),
          onTap: ConfirmDialog(
            title: 'Delete this plant?',
            message: 'You cannot get it back.',
            confirmText: 'Delete',
            dismissText: 'Cancel',
            onConfirm: [
              If(
                Not(Equals(thisIndex, -1)),
                then: [UpdateAppState.removeAtIndex('plants', thisIndex)],
              ),
              const NavigateBack(navigateToRootPageOnFailure: true),
            ],
          ),
        ),
        Button(
          'Back',
          name: 'PlantBackButton',
          variant: ButtonVariant.text,
          textColor: Colors.primaryText,
          width: double.infinity,
          height: 48,
          onTap: const NavigateBack(navigateToRootPageOnFailure: true),
        ),
      ],
    ),
  ),
);
```

- **`maxLines: 1`** keeps a name on one line. Without it, the Enter key starts a new line in the field.
- **A text field has no start value in a script.** `SetFormField` fills it when the page opens.
- **The new item replaces the whole old one.** Write every field of the data type in `Struct(...)`, also the ones that this page does not change. A field that you leave out is lost.
- **The Delete button is not red.** White letters on FlutterFlow's own red have a contrast of only 3.1 to 1, and small text needs at least 4.5 to 1. The word and the question say what happens. The red message on a light page has the same problem, and [this line](keyboard-and-forms.md#a-field-that-may-stay-empty-with-a-list-on-the-same-page) gives a darker red.
- **Look for -1 before you change or delete.** It means that the item is no longer there. Say so and stay on the page. Going back without a word would look as if the change was saved.
- The page never keeps the place of the plant. It looks for it again at the moment of the tap.

## Two small extras

We tried both in Chrome and on an iPhone simulator (2026-12-25).

- **A filter with a few choices.** Put it above the list, add a page state value for it, and give that value to the function that picks the items:

  ```dart
  final daysFilter = RadioGroup(
    name: 'DaysFilter',
    options: ['All', 'This week'],
    selected: 'All',
    vertical: false,
    onChanged: SetState('filter', const WidgetValue()),
  );
  ```

- **Share a text** from the page of one item: `onTap: Share(CustomFunction(plantName, args: thisPlant))`.

**Check:** add three plants. Search for the last one, open it from the short list, and change it. Then do the same and delete it. The other two must be exactly as before. Close the app, open it again, and look once more.
