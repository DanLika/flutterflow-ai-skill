# Pages, layout and components

The page and component snippets come from complete scripts that passed the FlutterFlow validator with SDK 0.0.41+1. The edits to existing pages were applied to a project on our own computer, not to a live one. For the full list of widgets and arguments, run `flutterflow ai docs ui`.

## Before you add anything

Look for a page or component in the project that already does something similar. Copy its spacing, colours and text styles. Use theme colours such as `Colors.primary` and text styles such as `Styles.bodyLarge` when the project uses them, so a later theme change still works.

```bash
flutterflow ai inspect <project-id> --page HomePage --outline
flutterflow ai resources <project-id>     # components, data types and other reusable parts
```

## A page

```dart
app.page(
  'BookPage',
  route: '/book',
  params: {'title': string},
  body: Scaffold(
    appBar: AppBar(title: 'Book'),
    body: Container(padding: 16, child: Text(PageParam('title'))),
  ),
);
```

A new FlutterFlow project already has a page called `HomePage`. Creating another one fails with `A page or component named "HomePage" already exists`. Pick another name for your first page and mark it `isInitial: true`.

`app.page` is for new apps. In an existing project, use `app.ensurePage` to add a page and `app.editPage` to change one. `ensurePage` does nothing when the page already exists, so it will not update that page.

Open a page and pass its parameter:

```dart
Button(
  'Open',
  onTap: Navigate('BookPage', params: {'title': 'The Lighthouse'}),
),
```

## Layout that does not break

- **A list inside a Column needs a limit on its height.** Wrap it: `Expanded(ListView(...))`.
- **Text beside an icon or checkbox in a Row** needs `Expanded(Text(...))`. Without it, long text can run off the screen.
- **Use `spacing:`** on a Column, Row or ListView for the gaps. You do not need empty boxes between items.
- **Do not set a fixed width for a full-width button.** Use `width: double.infinity`.

A dry run does not measure the screen. Look at the page in FlutterFlow at a small and a large phone size, with long text.

## A component

Make a component when the same block appears more than once.

```dart
final dynamic bookCard = app.component(
  'BookCard',
  params: {'title': string, 'author': string},
  body: Container(
    padding: 16,
    color: Colors.secondaryBackground,
    borderRadius: 12,
    child: Column(
      spacing: 4,
      crossAxis: CrossAxis.start,
      children: [
        Text(Param('title'), style: Styles.titleMedium),
        Text(Param('author'), color: Colors.secondaryText),
      ],
    ),
  ),
);
```

Place it like any other widget: `bookCard(title: 'The Lighthouse', author: 'A. Example')`.

`name` and `visible` are reserved. Do not use them as your own parameter names.

## Change an existing page

When a workspace is linked to a project, it has generated names for the pages in that project. Import them as `ff`. Replace `my_app_workspace` with the `name:` from the workspace's `pubspec.yaml`:

```dart
import 'package:my_app_workspace/flutterflow_project.dart' as ff;
```

First find the widget. `single` stops the script if there is no match or more than one, so you cannot change the wrong widget by accident:

```dart
final addButton = ff.Pages.booksPage.widgets.byText('Add a book').single;
```

`byText` also finds parts of a text. If it finds several widgets, use a longer text, or `byKey('...')` with a key from `inspect`.

Then make one change:

```dart
app.editPage(ff.Pages.booksPage, (page) {
  // Pick one of these.
  page.update(addButton, (patch) => patch.text('Add a new book'));
  page.update(addButton, (patch) => patch.color(Colors.secondary));
  page.ensureInsertedAfter(addButton, Text('Tap a box when you finish.', name: 'HintText'));
  page.ensureRemoved(addButton);
  page.ensureActions(
    addButton,
    triggerType: FFActionTriggerType.ON_TAP,
    actions: [Navigate(ff.Pages.addBookPage)],
  );
});
```

- `ensureActions` sets the whole list of actions for that tap. Read the current actions first and include the ones you want to keep.
- A widget you insert needs a `name:`. Without it, the script stops.
- Do not use `page.findByName('...')` or a page name as plain text for things that already exist. The script stops with `Typed SDK authoring validation failed`.
- **Do not run an insert script twice.** In our test, a second run of `ensureInsertedBefore` added the widget again.

The [edit example](../examples/edit_reading_list.dart) is a complete script that adds a page and a button that opens it.

We tested these edits on a project built on our own computer. We have not sent them to a live project, because that needs a paid plan.

- To point an agent at one widget, right-click it in the FlutterFlow editor and choose **Copy AI Selector**, then paste the result into the chat ([docs](https://docs.flutterflow.io/flutterflow-cli/build)).
- Every widget has a hidden ID, called a key. Keys can change when a page is rebuilt. Read them again after a push that changes the structure.
- To duplicate a widget in a raw edit (a script that changes the project data directly with `app.raw`), use `cloneNode(node, project: project)`. A plain `deepCopy()` keeps the old keys, and validation refuses two widgets with the same key.
