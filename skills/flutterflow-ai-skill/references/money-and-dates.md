# Money, dates and totals

With this page you can build a list of expenses: type an amount such as 12,50, choose a category and a date, see the newest first and the total of this month, and change or delete one. The same parts work for hours, distances or anything else that you add up.

How this page was checked: on 2026-12-25 we used these pages in a test app in Chrome, 390 points wide. We tried wrong amounts and dates, added three expenses, changed one, cancelled a delete, deleted one and opened the app again. On an iPhone simulator with a German region, the decimal keyboard had a comma. We added an expense there, opened it, cancelled a delete and started the app again. The page with the plants worked there too. Not tested on a real phone.

It uses the shape from [a list to one item](from-a-list-to-one-item.md): every item has an ID, and the page finds it by that ID. Read that page first.

## How to save it

- **Money: save whole cents,** so 12,50 becomes 1250. Decimal numbers make small mistakes when a computer adds them up. Cents do not.
- **A day without a time: save it as one number,** so 25 December 2026 becomes 20261225. It sorts correctly, and it cannot move to the day before in another time zone.
- For the exact moment when something happened, use `dateTime` instead.

```dart
final expense = app.struct('Expense', {
  'id': int_, 'cents': int_, 'category': string, 'day': int_,
});
app.state('expenses', listOf(expense), persisted: true);
```

## The small functions

```dart
final amountToCents = app.customFunction(
  'amountToCents',
  args: {'typed': string},
  returns: int_,
  description: '12,50 or 12.50 as 1250. 0 when it is not a clear amount.',
  code: r'''
final m = RegExp(r'^(\d{1,7})(?:[.,](\d{1,2}))?$').firstMatch((typed ?? '').trim());
if (m == null) return 0;
return int.parse(m.group(1)!) * 100 + int.parse((m.group(2) ?? '').padRight(2, '0'));
''',
);

final centsToAmount = app.customFunction(
  'centsToAmount',
  args: {'cents': int_},
  returns: string,
  description: '1250 as 12,50.',
  code: r'''
final c = cents ?? 0;
return '${c ~/ 100},${(c % 100).toString().padLeft(2, '0')}';
''',
);

final dateToDay = app.customFunction(
  'dateToDay',
  args: {'typed': string},
  returns: int_,
  description: '25.12.2026 as 20261225. 0 when the date does not exist.',
  code: r'''
final m = RegExp(r'^(\d{1,2})[./ ]+(\d{1,2})[./ ]+(\d{4})\.?$').firstMatch((typed ?? '').trim());
if (m == null) return 0;
final d = int.parse(m.group(1)!);
final month = int.parse(m.group(2)!);
final year = int.parse(m.group(3)!);
final real = DateTime(year, month, d, 12);
if (year < 2000 || real.month != month || real.day != d) return 0;
return year * 10000 + month * 100 + d;
''',
);

final dayToDate = app.customFunction(
  'dayToDate',
  args: {'day': int_},
  returns: string,
  description: '20261225 as 25.12.2026. Today when there is no day yet.',
  code: r'''
final now = DateTime.now();
final n = (day ?? 0) == 0 ? now.year * 10000 + now.month * 100 + now.day : day!;
return '${n % 100}.${n ~/ 100 % 100}.${n ~/ 10000}';
''',
);

final newestFirst = app.customFunction(
  'newestFirst',
  args: {'expenses': listOf(expense)},
  returns: listOf(expense),
  description: 'A sorted copy: the newest day first, then the last one added.',
  code: r'''
final sorted = [...?expenses];
sorted.sort((a, b) => a.day != b.day ? b.day.compareTo(a.day) : b.id.compareTo(a.id));
return sorted;
''',
);

final monthCents = app.customFunction(
  'monthCents',
  args: {'expenses': listOf(expense)},
  returns: int_,
  description: 'The total of this month, in cents.',
  code: r'''
final now = DateTime.now();
var total = 0;
for (final e in [...?expenses]) {
  if (e.day ~/ 100 == now.year * 100 + now.month) total += e.cents;
}
return total;
''',
);

final nextExpenseId = app.customFunction(
  'nextExpenseId',
  args: {'expenses': listOf(expense)},
  returns: int_,
  code: r'''
var highest = 0;
for (final e in [...?expenses]) {
  if (e.id > highest) highest = e.id;
}
return highest + 1;
''',
);

final expenseIndex = app.customFunction(
  'expenseIndex',
  args: {'expenses': listOf(expense), 'expenseId': int_},
  returns: int_,
  code: 'return (expenses ?? []).indexWhere((e) => e.id == expenseId);',
);

final expenseField = app.customFunction(
  'expenseField',
  args: {'expenses': listOf(expense), 'expenseId': int_, 'field': string},
  returns: string,
  description: 'One saved value as text. Empty for a new expense.',
  code: r'''
for (final e in [...?expenses]) {
  if (e.id != expenseId) continue;
  if (field == 'category') return e.category;
  if (field == 'day') return '${e.day}';
  return '${e.cents ~/ 100},${(e.cents % 100).toString().padLeft(2, '0')}';
}
return field == 'category' ? null : '';
''',
);

final textToNumber = app.customFunction(
  'textToNumber',
  args: {'text': string},
  returns: int_,
  code: "return int.tryParse(text ?? '') ?? 0;",
);

final expenseProblem = app.customFunction(
  'expenseProblem',
  args: {'cents': int_, 'category': string, 'day': int_},
  returns: string,
  description: 'What is wrong, or an empty text.',
  code: r'''
if ((cents ?? 0) == 0) return 'Enter an amount, such as 12,50.';
if ((category ?? '').isEmpty) return 'Choose a category.';
if ((day ?? 0) == 0) return 'Enter a date, such as 25.12.2026.';
return '';
''',
);
```

- **Write `[...?expenses]` when you go through a list with `for`,** not `(expenses ?? [])`. See [why](custom-code.md#custom-function-write-only-the-body).
- **Sort a copy.** `[...?expenses]` makes one. `expenses.sort(...)` would change the saved list.
- `1.234,50` is refused, because it is not clear which mark is the decimal one. Ask the user how they write amounts and dates, and change the functions to that. In the United States, the month comes first.

## The list with the total

```dart
final allExpenses = {'expenses': AppState('expenses')};

app.ensurePage(
  'SpendingPage',
  route: '/spending',
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      crossAxis: CrossAxis.start,
      children: [
        Text('Spent this month'),
        Text(
          CustomFunction(centsToAmount, args: {
            'cents': CustomFunction(monthCents, args: allExpenses),
          }),
          name: 'MonthTotalText',
          style: Styles.displaySmall,
        ),
        Text(
          'Nothing here yet. Add your first expense.',
          name: 'NoExpensesText',
          visible: Equals(Count(AppState('expenses')), 0),
        ),
        Expanded(
          ListView(
            name: 'ExpenseList',
            source: CustomFunction(newestFirst, args: allExpenses),
            spacing: 8,
            itemBuilder: (item) => Container(
              name: 'ExpenseRow',
              width: double.infinity,
              padding: 16,
              color: Colors.secondaryBackground,
              borderRadius: 12,
              onTap: Navigate('ExpensePage', params: {'expenseId': item['id']}),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    Column(
                      spacing: 4,
                      crossAxis: CrossAxis.start,
                      children: [
                        Text(item['category'], style: Styles.titleMedium),
                        Text(CustomFunction(dayToDate, args: {'day': item['day']})),
                      ],
                    ),
                  ),
                  Text(CustomFunction(centsToAmount, args: {'cents': item['cents']})),
                ],
              ),
            ),
          ),
        ),
        Button(
          'Add an expense',
          name: 'AddExpenseButton',
          width: double.infinity,
          height: 48,
          onTap: Navigate('ExpensePage', params: {'expenseId': 0}),
        ),
      ],
    ),
  ),
);
```

## Add, change and delete

```dart
DslExpression saved(String field) => CustomFunction(expenseField, args: {
  'expenses': AppState('expenses'),
  'expenseId': PageParam('expenseId'),
  'field': field,
});
final typedCents = CustomFunction(amountToCents, args: {
  'typed': WidgetState('AmountField', WidgetStateProperty.text),
});
final typedDay = CustomFunction(dateToDay, args: {
  'typed': WidgetState('DateField', WidgetStateProperty.text),
});
final chosenCategory = WidgetState('CategoryField', WidgetStateProperty.value);
final thisExpenseIndex = CustomFunction(expenseIndex, args: {
  'expenses': AppState('expenses'),
  'expenseId': PageParam('expenseId'),
});
const goBack = NavigateBack(navigateToRootPageOnFailure: true);

app.ensurePage(
  'ExpensePage',
  route: '/expense',
  params: {'expenseId': int_.withDefault(0)},
  state: {'problem': string.withDefault('')},
  onLoad: [
    SetFormField('AmountField', saved('cents')),
    SetFormField(
      'DateField',
      CustomFunction(dayToDate, args: {
        'day': CustomFunction(textToNumber, args: {'text': saved('day')}),
      }),
    ),
  ],
  body: Scaffold(
    body: Column(
      scrollable: true,
      padding: 16,
      spacing: 12,
      crossAxis: CrossAxis.start,
      children: [
        TextField(name: 'AmountField', label: 'Amount, such as 12,50', maxLines: 1),
        Text('Category'),
        Dropdown(
          name: 'CategoryField',
          hint: 'Choose a category',
          options: ['Food', 'Transport', 'Home', 'Other'],
          value: saved('category'),
        ),
        TextField(name: 'DateField', label: 'Date (day.month.year)', maxLines: 1),
        Text(
          State('problem'),
          name: 'ExpenseProblemText',
          color: Colors.error,
          visible: Not(Equals(State('problem'), '')),
        ),
        Button(
          'Save',
          name: 'SaveExpenseButton',
          width: double.infinity,
          height: 48,
          onTap: [
            SetState(
              'problem',
              CustomFunction(expenseProblem, args: {
                'cents': typedCents,
                'category': chosenCategory,
                'day': typedDay,
              }),
            ),
            If(
              Equals(State('problem'), ''),
              then: [
                If(
                  Equals(PageParam('expenseId'), 0),
                  then: [
                    UpdateAppState.addToList(
                      'expenses',
                      Struct(expense, {
                        'id': CustomFunction(nextExpenseId, args: allExpenses),
                        'cents': typedCents,
                        'category': chosenCategory,
                        'day': typedDay,
                      }),
                    ),
                    goBack,
                  ],
                  orElse: [
                    If(
                      Equals(thisExpenseIndex, -1),
                      then: [SetState('problem', 'This expense was already deleted.')],
                      orElse: [
                        UpdateAppState.updateItemAtIndex(
                          'expenses',
                          thisExpenseIndex,
                          Struct(expense, {
                            'id': PageParam('expenseId'),
                            'cents': typedCents,
                            'category': chosenCategory,
                            'day': typedDay,
                          }),
                        ),
                        goBack,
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
          name: 'DeleteExpenseButton',
          variant: ButtonVariant.outlined,
          textColor: Colors.primaryText,
          width: double.infinity,
          height: 48,
          visible: Not(Equals(PageParam('expenseId'), 0)),
          onTap: ConfirmDialog(
            title: 'Delete this expense?',
            message: 'You cannot get it back.',
            confirmText: 'Delete',
            dismissText: 'Cancel',
            onConfirm: [
              If(
                Not(Equals(thisExpenseIndex, -1)),
                then: [UpdateAppState.removeAtIndex('expenses', thisExpenseIndex)],
              ),
              goBack,
            ],
          ),
        ),
        Button(
          'Back',
          name: 'ExpenseBackButton',
          variant: ButtonVariant.text,
          textColor: Colors.primaryText,
          width: double.infinity,
          height: 48,
          onTap: goBack,
        ),
      ],
    ),
  ),
);

app.editPage('ExpensePage', (page) {
  page.update(
    page.findByName('AmountField'),
    (patch) => patch.keyboardType(KeyboardType.decimal),
  );
});
```

# What is due now, with a button in every row

"Water every 3 days" needs the day when it was last done. To count the days between two dates, save the day as **the number of days since 1970**. 0 means that it was never done.

```dart
final plant = app.struct('Plant', {
  'id': int_, 'name': string, 'days': int_, 'wateredDay': int_,
});
app.state('plants', listOf(plant), persisted: true);

// Dart text that three functions share. It goes to the start of each body.
const dayHelp = r'''
final now = DateTime.now();
final today = DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 86400000;
int daysLeft(PlantStruct p) => p.wateredDay <= 0 ? 0 : p.wateredDay + p.days - today;
''';

final mostUrgentFirst = app.customFunction(
  'mostUrgentFirst',
  args: {'plants': listOf(plant)},
  returns: listOf(plant),
  description: 'A sorted copy: the plant that waits longest comes first.',
  code: dayHelp + r'''
final sorted = [...?plants];
sorted.sort((a, b) {
  final byDay = daysLeft(a).compareTo(daysLeft(b));
  return byDay != 0 ? byDay : a.id.compareTo(b.id);
});
return sorted;
''',
);

final needWaterLine = app.customFunction(
  'needWaterLine',
  args: {'plants': listOf(plant)},
  returns: string,
  description: 'The line above the list.',
  code: dayHelp + r'''
final n = [...?plants].where((p) => daysLeft(p) <= 0).length;
if (n == 0) return 'No plants need water';
return n == 1 ? '1 plant needs water' : '$n plants need water';
''',
);

final waterText = app.customFunction(
  'waterText',
  args: {'plants': listOf(plant), 'plantId': int_},
  returns: string,
  description: 'When this plant needs water.',
  code: dayHelp + r'''
for (final p in [...?plants]) {
  if (p.id != plantId) continue;
  final left = daysLeft(p);
  if (left > 1) return 'Water in $left days';
  return left == 1 ? 'Water tomorrow' : 'Needs water now';
}
return '';
''',
);

final wateredToday = app.customFunction(
  'wateredToday',
  args: {'plants': listOf(plant), 'plantId': int_},
  returns: listOf(plant),
  description: 'The same list, with today as the last day for one plant.',
  code: r'''
final now = DateTime.now();
final today = DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 86400000;
final all = [...?plants];
for (final p in all) {
  if (p.id == plantId) p.wateredDay = today;
}
return all;
''',
);

final allPlants = {'plants': AppState('plants')};

app.ensurePage(
  'WateringPage',
  route: '/watering',
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      crossAxis: CrossAxis.start,
      children: [
        Text(
          CustomFunction(needWaterLine, args: allPlants),
          name: 'NeedWaterText',
          style: Styles.titleLarge,
        ),
        Expanded(
          ListView(
            name: 'WateringList',
            source: CustomFunction(mostUrgentFirst, args: allPlants),
            spacing: 8,
            itemBuilder: (item) => Container(
              name: 'WateringRow',
              width: double.infinity,
              padding: 16,
              color: Colors.secondaryBackground,
              borderRadius: 12,
              onTap: Navigate('PlantPage', params: {'plantId': item['id']}),
              child: Column(
                spacing: 8,
                crossAxis: CrossAxis.start,
                children: [
                  Text(item['name'], style: Styles.titleMedium),
                  Text(CustomFunction(waterText, args: {
                    'plants': AppState('plants'),
                    'plantId': item['id'],
                  })),
                  Button(
                    'Watered today',
                    name: 'WateredButton',
                    width: 160,
                    height: 48,
                    onTap: [
                      UpdateAppState.set(
                        'plants',
                        CustomFunction(wateredToday, args: {
                          'plants': AppState('plants'),
                          'plantId': item['id'],
                        }),
                      ),
                      Snackbar('Saved for today.'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);
```

- **The button and the row are two different taps.** In our test, the button did not open the page of the plant, and a tap on the rest of the row did.
- **`wateredToday` changes one field and keeps the others.** Use such a function on the page that changes the name and the days too. A whole new `Struct(...)` there would erase the date if it leaves it out.
- **After the tap, the row moves down,** because the list is sorted. A quick second tap can hit the next plant. If that is a problem, sort by name and only show the text.
- **Plants saved before this field existed count as "needs water now".** Ask the user if that is right.
- If `Plant` is already in the project, do not declare it again. [Add the field](saved-data-and-updates.md#add-a-field-to-a-data-type) in a first push.
- "Today" is the date on the phone at the moment when the page is drawn. An app that stays open after midnight shows the old answer until something on the page changes.

**Check:** add three expenses, one of them in the last month, and add up the total yourself. Change the one in the middle. The other two must stay the same. For the second page, tap the button in one row and look at all the others.
