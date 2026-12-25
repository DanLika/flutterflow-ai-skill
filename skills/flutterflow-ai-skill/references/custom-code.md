# Custom code

Custom code is Dart that you write yourself inside a FlutterFlow project. Use it for the part that FlutterFlow cannot do, and keep that part small. A whole page written as one custom widget can no longer be edited visually.

## Which kind?

| Kind | Use it for | Example |
|---|---|---|
| Custom function | A quick calculation or text change, with an answer right away | "2 of 5 finished" |
| Custom action | Work that takes time or needs a package | Read a file, call a service |
| Custom widget | Something to look at that FlutterFlow does not have | A special chart |

Before you write one, check the widgets and actions FlutterFlow already has. Then check whether a component is enough.

## Custom function: write only the body

FlutterFlow writes the first line from `args` and `returns`. Give it just the inside:

```dart
final progressLabel = app.customFunction(
  'progressLabel',
  args: {'finished': int_, 'total': int_},
  returns: string,
  code: r"return '${finished ?? 0} of ${total ?? 0} finished';",
  description: 'Text for the reading progress line.',
);
```

Use the result where a value goes: `Text(CustomFunction(progressLabel, args: {'finished': 2, 'total': 5}))`. For a list of your own data type, write `args: {'books': listOf(book)}` and read the fields in the body with `b.finished`.

A function cannot have imports and cannot read app state by itself. Pass the value in as an argument ([docs](https://docs.flutterflow.io/concepts/custom-code/custom-functions)).

**The dry run does not check this code.** A full function here, a misspelled name or an argument that is called `plant` in `args` and `plants` in the code all pass. See [how to check it](#check-it-properly).

**Every argument can be empty (`null`), also a list.** FlutterFlow writes the function as `int? countFinished(List<BookStruct>? books)`. So write `(books ?? [])` or `(total ?? 0)` before you use a value. Without it, a call such as `books.where(...)` does not build (tested with the code exported from a live project, 2026-12-23), and a text can show the word `null`. The dry run does not warn you about either.

**When you go through a list with `for`, write `[...?books]`.** With `(books ?? [])` there, Dart no longer knows what kind of items the list has. Then `total += b.pages` does not build, and a misspelled field name is not found by any check, only when the app runs (tested with the Dart analyzer, 2026-12-25). In `(books ?? []).where(...)` it is fine.

```dart
final totalPages = app.customFunction(
  'totalPages',
  args: {'books': listOf(book)},
  returns: int_,
  code: '''
var total = 0;
for (final b in [...?books]) {
  total += b.pages;
}
return total;
''',
);
```

The `r` before the quote stops your script from filling in `$finished` too early. Without it, Dart looks for `finished` in the script and fails.

## Custom action: write the whole function

An action always returns a `Future`. The name in the code must match the name you register.

```dart
final dynamic loadGreeting = app.customAction(
  'loadGreeting',
  args: {'name': string},
  returns: string,
  code: r"""
Future<String> loadGreeting(String? name) async {
  await Future<void>.delayed(const Duration(milliseconds: 200));
  return 'Hello, ${name ?? 'reader'}';
}
""",
  description: 'Builds a greeting after a short wait.',
);
```

The next step needs a place to keep the answer. Declare it with `app.state('greeting', string);`. Then call the action and use its result:

```dart
onTap: [
  CallCustomAction(
    loadGreeting,
    args: {'name': 'Reader'},
    outputAs: 'greetingResult',
  ),
  UpdateAppState.set('greeting', ActionOutput('greetingResult')),
],
```

Write `String? name` with the question mark, and say what happens when the value is empty.

If the code needs a package, put the `import` lines at the top of `code:`.

In a real action, decide what happens when the network fails or the user closes the page before it finishes. A simple way: return `ok` or a message, and go on only when the answer is `ok`. See [deleting an account](deleting-an-account.md#the-action) for an example.

## Custom widget

```dart
class ProgressDots extends StatefulWidget {
  const ProgressDots({super.key, this.width, this.height, this.total});

  final double? width;
  final double? height;
  final int? total;

  @override
  State<ProgressDots> createState() => _ProgressDotsState();
}

class _ProgressDotsState extends State<ProgressDots> {
  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.width,
        height: widget.height,
        child: Wrap(
          spacing: 4,
          children: [
            for (var i = 0; i < (widget.total ?? 0); i++)
              const Icon(Icons.circle, size: 12),
          ],
        ),
      );
}
```

Register it with its own settings. To give it a size in a script, put it in a Container that has one:

```dart
const widgetCode = r'''
// the class above
''';

final dynamic dots = app.customWidget(
  'ProgressDots',
  parameters: {'total': int_},
  description: 'One dot per book.',
  code: widgetCode,
);

// inside a page:
Container(width: 200, height: 24, child: dots(total: 5)),
```

- **Keep `width` and `height` in the class.** FlutterFlow needs both to size the widget ([docs](https://docs.flutterflow.io/concepts/custom-code/custom-widgets)). Do not list them under `parameters:` (the CLI answers that the names are reserved), and do not pass them in the script (it answers `Unknown parameter(s)`). You can set them in the editor.
- **Use a `StatefulWidget`.** In an earlier test, the FlutterFlow editor refused to save a `StatelessWidget` that the CLI had accepted.
- **Let your own settings be empty.** Write `final int? total;` and use `widget.total ?? 0`. Someone can place the widget in the editor without filling in every field.
- **Leave out the `material.dart` import.** FlutterFlow adds it.

## Packages from pub.dev

Add the package in the same script as the code that uses it:

```dart
app.pubDependency('intl', '^0.20.0');
```

The CLI does not choose a package or a version for you. Check that the package supports every platform the app runs on and that it is still maintained. The version above is only an example. First look in `generated_code/pubspec.yaml`. If the package is already there, do not add it again.

## Changing code that already exists

`app.customFunction`, `app.customAction` and `app.customWidget` create new items. In a later script, the same declaration does nothing. The same name with different code stops with an error (tested with a function, 2026-12-23). So to **use** an existing function in a later script, write the same declaration again, with exactly the live code, and call it as before (dry run, 2026-12-25).

To change an existing item, read its current code first, save a copy of it, and keep the parts you were not asked to change. Then use the matching update call: `updateCustomFunction`, `updateCustomAction` or `updateCustomWidget`. This prints the current code of every custom function and stops without a push:

```dart
app.raw((project) {
  for (final f in listCustomFunctions(project)) {
    print('${f.identifier.name}\n${f.code}');
  }
  throw StateError('READ_DONE: nothing was pushed');
});
```

For actions and widgets, use `listCustomActions` and `listCustomWidgets`. This changes one function, in a second script:

```dart
app.raw((project) {
  // The code that you read and saved.
  const oldCode = r"return '${finished ?? 0} of ${total ?? 0} finished';";
  final live = listCustomFunctions(project)
      .singleWhere((f) => f.identifier.name == 'progressLabel');
  if (live.code.trim() != oldCode) {
    throw StateError('progressLabel is not the code you read. Nothing was pushed.');
  }
  updateCustomFunction(
    project,
    name: 'progressLabel',
    code: r"return '${finished ?? 0} of ${total ?? 0} done';",
  );
});
```

The comparison is needed because FlutterFlow does not warn you when someone else has changed the code since you read it. The rest of the item stays as it is. So if the new code of a widget has a new setting, FlutterFlow does not know about it yet. Add the setting with `app.editCustomWidget(ff.CustomWidgets.progressDots, (widget) => widget.ensureParam('total', int_, defaultValue: 0));`. A widget that is already on a page does not get the `defaultValue`: in our exported app its new setting stayed empty. So handle the empty value in the code (`widget.total ?? 0`), and set the value on the page where you need another one. We pushed both shapes to a live test project and used the exported app (2026-12-24). Do a dry run, ask the user before the push, and read the code back afterwards. To go back, push the saved copy the same way.

The old code alone does not remove a setting that you added. First remove its value from every place that uses the widget. Then, together with the old code, pass the live list without that one setting. Here `live` is the widget from `listCustomWidgets(project)`:

```text
parameters: live.parameters.where((p) => p.identifier.name != 'total').toList()
```

Do not write the list again by hand. Each setting has a hidden key, and the places that use the widget find their values by that key.

Do not copy a file out of `generated_code/` and send it back as the new code. FlutterFlow adds its own lines at the top of that file, and they would be added twice.

## Check it properly

The CLI checks the format, the names and the shape of custom code. It does not check that the code fits the rest of your project. A wrong field name or a missing import can pass a dry run. In our test, a widget with a misspelled setting name in its code passed too.

1. The workspace has a scratch folder called `.ffai_staging`. Put the code in a file under `.ffai_staging/lib/`. For a widget, add `import 'package:flutter/material.dart';` at the top of this test file only. For a custom function, wrap the body in a complete function in this test file, such as `String? progressLabel(int? finished, int? total) { ... }`. Keep the question marks, because FlutterFlow writes them too.
2. Prepare the folder once, then run `dart analyze .ffai_staging/` and fix the errors. You need Flutter for this, and a fresh `generated_code/` (run `flutterflow ai refresh-context <project-id>` first). So it only works for a project that already exists. For a new app, use the [short check](#a-short-check-for-functions) before the first push, and these two steps after it.
   - Open `.ffai_staging/pubspec.yaml`. Under `dependencies:` it says `generated_code:`. Replace that one word with the `name:` from `generated_code/pubspec.yaml`. Leave the `path:` line as it is. Without this, the next command stops with `"name" field doesn't match expected name`.
   - Run `flutter pub get` inside `.ffai_staging`.
   - We tested this on 2026-12-23. It found a misspelled setting name that a dry run lets through. A warning about `flutter_lints` in `analysis_options.yaml` is harmless. If you see `Undefined class 'Widget'`, the preparation did not work.
3. Copy the code into your script without the added import, and do a dry run. For a custom function, copy only the body.
4. After the push of a custom widget, the editor shows the warning `Custom widgets have not been compiled or validated`. Click it. FlutterFlow then checks the code. In our test the warning went away when the code was right (2026-12-24).
5. Run the app from FlutterFlow and use the feature ([ways to run it](https://docs.flutterflow.io/testing/run-your-app)). Only that shows that the code works. If the code calls a paid or AI service, ask before the first real call and say how many calls you will make. Test with a fixed sample answer first.

### A short check for functions

This works before the first push too, because it needs no project. Make one file outside `dsl/`, for example `check/functions.dart`. Write a small class with the same name as the data type plus `Struct`, and put every body in a complete function:

```dart
class BookStruct {
  BookStruct(this.pages);
  final int pages;
}

int? totalPages(List<BookStruct>? books) {
  var total = 0;
  for (final b in [...?books]) {
    total += b.pages;
  }
  return total;
}

void main() {
  print(totalPages([BookStruct(120), BookStruct(80)])); // 200
  print(totalPages(null)); // 0
}
```

Run `dart analyze check/functions.dart`, and then `dart run check/functions.dart` to see the answers. Try an empty list and wrong input too. Every function in the project has a `?` after its arguments and its result, so write it here as well.
