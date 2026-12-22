# Pages, layout and components

The page and component snippets come from complete scripts that passed the FlutterFlow validator with SDK 0.0.41+1. The last section, about existing pages, was not run. For the full list of widgets and arguments, run `flutterflow ai docs ui`.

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

## Change one widget on an existing page

The workspace has generated names for the pages in your project. Import them and point at the exact widget. Replace `my_app_workspace` with the `name:` from the workspace's `pubspec.yaml`:

```dart
import 'package:my_app_workspace/flutterflow_project.dart' as ff;

app.editPage(ff.Pages.homePage, (page) {
  page.update(page.findByName('SaveButton'), (patch) {
    patch.text('Save changes');
  });
});
```

This snippet follows the SDK's own guide (`flutterflow ai docs edit-apis`). We could not run it for this release, because opening an existing project needs a paid plan.

- To point an agent at one widget, right-click it in the FlutterFlow editor and choose **Copy AI Selector**, then paste the result into the chat ([docs](https://docs.flutterflow.io/flutterflow-cli/build)).
- Every widget has a hidden ID, called a key. Keys can change when a page is rebuilt. Read them again after a push that changes the structure.
- To duplicate a widget in a raw edit (a script that changes the project data directly with `app.raw`), use `cloneNode(node, project: project)`. A plain `deepCopy()` keeps the old keys, and validation refuses two widgets with the same key.
