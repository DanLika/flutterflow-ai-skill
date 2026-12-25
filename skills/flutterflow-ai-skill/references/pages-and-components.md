# Pages, layout and components

The page and component snippets come from complete scripts that passed the FlutterFlow validator with SDK 0.0.41+1. The edits to existing pages were applied to a project on our own computer, and two of them also to a live test project. To find a widget, run `flutterflow ai docs search "progress bar"`. For its arguments, run `flutterflow ai docs symbol ProgressBar.linear`. Calls on the app need `app.` in front, such as `flutterflow ai docs symbol app.themeColor`. Calls on a page edit need `EditWidgetEditor.`, such as `flutterflow ai docs symbol EditWidgetEditor.ensureInsertedBefore`.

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

A new FlutterFlow project already has a page called `HomePage`. Creating another one fails with `A page or component named "HomePage" already exists`. Pick another name for your first page and mark it `isInitial: true`. When your script marks another page with `isInitial: true`, the dry run can list `HomePage` as removed. That is normal for a new app: it is the empty starter page. In a project that you made in the FlutterFlow editor, `HomePage` stays, and only the start page changes (tested 2026-12-24).

`app.page` creates a page and stops with an error when the name already exists. In an existing project, `app.ensurePage` is safer for adding a page: it does nothing when the page is already there, so it will not update that page either. Use `app.editPage` to change one.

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
- **Do not use a Checkbox to change its own item in a list of your own data type.** In the exported app, with a list in app state, it showed a tick after the second tap, although the saved value was *not finished* (tested 2026-12-23). The exported code remembers the tick by the content of the item, so expect the same in page state. Use two icon buttons with `visible:`, as in the [example app](../examples/reading_list.dart).
- **Give a page its own Back button.** In light mode the automatic arrow of `AppBar` was white on an almost white bar in our exported app. Add a Back button to the page, or give the arrow the colour of the text. For that, give the `AppBar` a name, here `AppBar(title: 'Book', name: 'TopBar')`, and add this after the page (tested 2026-12-25 in Chrome and on an iPhone simulator, in light mode):

  ```dart
  app.editPage('BookPage', (page) {
    page.mutateNode(page.findByName('TopBar'), (node) {
      node.props.appBar.backButtonColorValue = FFColorValue(
        inputValue: FFColor(themeColor: FFColor_ThemeColor.PRIMARY_TEXT),
      );
    });
  });
  ```

- **Use `spacing:`** on a Column, Row or ListView for the gaps. You do not need empty boxes between items.
- **Do not set a fixed width for a full-width button.** Use `width: double.infinity`. Not directly inside a Row: there, wrap the button in `Expanded`. The dry run accepts the wrong version, but the page breaks when it runs: in our test, both buttons in the row disappeared (2026-12-24). So before you insert a button next to another one, look with `inspect` whether they are in a Row or a Column.
- **Give a button a height.** Without one, the buttons of our example app were only 28 pixels high in a web browser, which is hard to hit with a finger (measured 2026-12-24). `height: 48` is a good size. Give it a width too, such as `width: double.infinity`. Without one, the button was only as wide as its text, and the text touched the edges.

A dry run does not measure the screen. Look at the page in FlutterFlow at a small and a large phone size, with long text.

More: [layout that fits](layout-that-fits.md), [keyboard and forms](keyboard-and-forms.md), [sheets and dialogs](sheets-and-dialogs.md), [lists and images](lists-and-images.md) and [animations](animations.md).

## The usual parts of a first app

This example has light and dark colours, a list with an empty text, a form with a required field, a Save button below the scrolling part and a bottom navigation. The script passes the check on our computer with SDK 0.0.41+1. We also pushed it to a new test project, with other page names, and used it in Chrome in light and dark mode (2026-12-24). We have not run it on a phone.

```dart
app.themeColor('primary', 0xFF2B7B60, dark: 0xFF7BD3AC);
app.darkMode(enabled: true);

final book = app.struct('Book', {'title': string, 'finished': bool_});
app.state('books', listOf(book), persisted: true);

final countFinished = app.customFunction(
  'countFinished',
  args: {'books': listOf(book)},
  returns: int_,
  description: 'Counts the finished books.',
  code: 'return (books ?? []).where((b) => b.finished).length;',
);

final shelf = app.page(
  'ShelfPage',
  route: '/shelf',
  isInitial: true,
  body: Scaffold(
    body: Container(
      padding: 16,
      child: Column(
        spacing: 12,
        children: [
          Text(
            'No books yet',
            name: 'EmptyText',
            visible: Equals(Count(AppState('books')), 0),
          ),
          Expanded(
            ListView(
              source: AppState('books'),
              itemBuilder: (book) => Text(book['title']),
            ),
          ),
          Text(CustomFunction(countFinished, args: {'books': AppState('books')})),
        ],
      ),
    ),
  ),
);

final add = app.page(
  'AddBookPage',
  route: '/add',
  body: Scaffold(
    body: Container(
      padding: 16,
      child: Column(
        spacing: 12,
        children: [
          Expanded(
            Column(scrollable: true, children: [
              Form(
                name: 'BookForm',
                child: TextField(
                  name: 'TitleField',
                  label: 'Title',
                  required: true,
                ),
              ),
            ]),
          ),
          Button(
            'Save',
            name: 'SaveButton',
            width: double.infinity,
            height: 48,
            textColor: Colors.primaryBackground,
            onTap: [
              ValidateForm('BookForm'),
              UpdateAppState.addToList(
                'books',
                Struct(book, {
                  'title': WidgetState('TitleField', WidgetStateProperty.text),
                  'finished': false,
                }),
              ),
              ClearTextField('TitleField'),
              Snackbar('Saved'),
            ],
          ),
        ],
      ),
    ),
  ),
);

app.bottomNav(items: [
  BottomNavItem(shelf, icon: 'home'),
  BottomNavItem(add, icon: 'add'),
]);

// The words under the icons. Without this part, the menu has only icons.
app.raw((project) {
  project.ensureNavBar()
    ..showSelectedLabels = true
    ..showUnselectedLabels = true;
  const words = {'ShelfPage': 'Books', 'AddBookPage': 'Add'};
  words.forEach((page, word) {
    findPage(project, name: page)!.node.props.scaffold.ensureNavBarItem().label =
        FFText(textValue: FFStringValue(inputValue: word));
  });
});
```

- **Empty list:** `empty:` and `loading:` on a ListView work only with `query:` (a database list). For a list from app state, show a text with `visible:` as above.
- **Form:** `ValidateForm` comes first, so the other actions run only when the form is valid. `ClearTextField` empties the field after saving. Without it, a second tap on Save adds the same book again. `required: true` accepts a name made of spaces only, because the generated check looks only for an empty text.
- **Typed text:** read it from the field with `WidgetState('TitleField', WidgetStateProperty.text)`, as above. Do not save it with `onChanged: SetState(...)` for a button. In the exported code `onChanged` waits 2 seconds after the last key, so a quick tap on the button uses old or empty text (seen 2026-12-23).
- **Words in the menu:** `BottomNavItem` has no setting for them. Without the last part of the example, the exported menu showed only icons, and their names were empty, so a screen reader has nothing to say either (2026-12-25).
- **A page in the menu is made again every time the user comes back to its tab.** Its page state and typed text are gone, and its `onLoad` runs again. Keep what must stay in app state.
- **Bottom navigation:** put your start page first in `app.bottomNav`. In our exported app, the app opened the first item of the bar, although another page in the bar had `isInitial: true`. A second script with `app.bottomNav` added its items to the bar and did not remove the old ones. Removing a page also removed its item from the bar (all three seen 2026-12-24).
- **Saved message:** look at it in light mode after the first push. In our test app, the message from the first push was white on a transparent background. In a later test project it was easy to read (2026-12-24). If yours is hard to read, set its background colour in FlutterFlow.
- **Dark mode:** without `textColor:`, the text of a filled button is always white. When `primary` is a light colour in dark mode, nobody can read it: white on our light green has a contrast of 1.8 to 1, and small text needs at least 4.5 to 1. What to do depends on your `primary` colour:
  - Dark in light mode and light in dark mode, as in this example: `textColor: Colors.primaryBackground` on every filled button. The contrast is then 4.6 and 8.8.
  - The same dark colour in both modes, as in a new FlutterFlow project: leave `textColor:` out. White has a contrast of 6.7 there, and `primaryBackground` would only have 2.3 in dark mode.
  - A button without a fill (`ButtonVariant.text` or `ButtonVariant.outlined`): FlutterFlow gives its text the colour `primary`. In a new project that has a contrast of only 2.3 on the dark page. Write `textColor: Colors.primaryText`.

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

First find the widget. `single` stops the script if there is no match or more than one, so the script does not have to guess:

```dart
final addButton = ff.Pages.booksPage.widgets.byText('Add a book').single;
```

`byText` also finds parts of a text. If it finds several widgets, use a longer text, or `byKey('...')` with a key from `inspect`.

Then make one change:

```dart
app.editPage(ff.Pages.booksPage, (page) {
  // Pick one of these.
  page.update(addButton, (patch) => patch.text('Add a new book'));
  page.update(addButton, (patch) => patch.color(Colors.primary));
  page.ensureInsertedAfter(addButton, Text('Tap a box when you finish.', name: 'HintText'));
  page.ensureRemoved(addButton);
  page.ensureActions(
    addButton,
    triggerType: FFActionTriggerType.ON_TAP,
    actions: [Navigate(ff.Pages.addBookPage)],
  );
});
```

- `ensureActions` sets the whole list of actions for that tap. Read the current actions first with `flutterflow ai inspect <project-id> --node <key>` and include the ones you want to keep. `inspect` cannot show every action. Where it prints `unsupported`, do not guess: ask the user what the button does, or look at it in the editor or in the exported page, before you replace it.
- A widget you insert needs a `name:` that no other widget on the page has. Without a name, the script stops. If the widget next to that place has the same type and the same name, the script **replaces** it. In our test an existing button lost its text and its tap action this way, and the dry run still passed (2026-12-23).
- App state and data types need the generated names too: `UpdateAppState.addToList(ff.AppState.books, Struct(ff.Structs.book, {...}))`. With a plain name, an action that changes app state usually stops with `Use ff.AppState.books instead of a raw app-state name`. In a widget that you insert, and when you only read a value, a plain name can pass. So do not rely on this check: use the generated name everywhere. Page state has one too: `State(ff.Pages.addBookPage.state.problem)`, also in `SetState`. Only a page parameter stays plain text: `PageParam('bookId')`.
- Do not use `page.findByName('...')` or a page name as plain text for things that already exist. The script usually stops with a message that starts with `Use ff.Pages.` or `Use Navigate(ff.Pages.`. A page name inside a widget that you insert can pass, but use the generated name there too.
- **After an insert, a removal or a move, find the widget again by its key.** `addButton` above remembers a place on the page, not the button itself. If the same script first puts something in front of it, the next change goes to the wrong widget, and the dry run still passes (tested 2026-12-23). `page.findByKey(addButton.key)` always finds the right one. For the same reason, run `refresh-context` before you write the script.
- **`page.ensureReplaced(old, newWidget)` puts another widget in the same place, but it forgets `Expanded`.** A list that filled the rest of the page then has no height limit any more, and the dry run still passes. Give the new widget a `name:` and add `page.mutateNode(page.findByName('NewList'), (node) => setExpanded(node, flex: 1));` with the import from [move existing widgets](#move-existing-widgets).
- **A page that exists has no `state:` in the script.** Add a value with `app.editPageState(ff.Pages.booksPage, (state) => state.ensureField('filter', string.withDefault('All')));`.
- **Do not run an insert script twice.** The result depends on what is next to that place. If the copy from the first run is still there, the second run replaces it, and later changes to that widget are lost. If something else is there now, you get a second copy. We saw both in our tests.

### Some settings only work after the widget is made

A maximum width, an animation, the colour of the back arrow and the loading circle of a button cannot be set where you create the widget. You do not need a second push for them. After the page, in the same script, write `app.editPage('BookPage', (page) { ... })` with the plain name of the page, and find the widget with `page.findByName('...')`. This is only for a page that the same script makes. It also works in the first script of a new app (dry run, 2026-12-25).

### Move existing widgets

A moved widget keeps its key, its look and its actions. Do not build it again. This puts two buttons side by side, equally wide. It needs one more import:

```text
import 'package:flutterflow_ai/src/helpers/widget_helpers.dart'
    show setExpanded;
```

```dart
final aboutButton = ff.Pages.booksPage.widgets.byText('About').single;

app.editPage(ff.Pages.booksPage, (page) {
  final add = page.findByKey(addButton.key);
  final about = page.findByKey(aboutButton.key);
  page.ensureInsertedBefore(
    add,
    Row(name: 'ButtonRow', spacing: 12, children: []),
  );
  page.ensureMovedTo(add, page.findByName('ButtonRow'));
  page.ensureMovedTo(about, page.findByName('ButtonRow'));
  page.mutateNode(add, (node) => setExpanded(node, flex: 1));
  page.mutateNode(about, (node) => setExpanded(node, flex: 1));
});
```

`findByName` works here because the same script made the row. `setExpanded` does the job of `Expanded` for a widget that already exists. We pushed this to a live test project and used the exported app in Chrome (2026-12-24): both buttons were equally wide, and each still opened its page.

**To add a new button to a row that already exists,** insert it without `width:` and make it `Expanded` in the same script (same import as above). `ensureInsertedAfter` does not accept `Expanded(Button(...))`. We pushed this shape and used it in Chrome (2026-12-24):

```dart
app.editPage(ff.Pages.booksPage, (page) {
  page.ensureInsertedAfter(
    page.findByKey(addButton.key),
    Button('Help', name: 'HelpButton', height: 48, onTap: Navigate(ff.Pages.addBookPage)),
  );
  page.mutateNode(
    page.findByName('HelpButton'),
    (node) => setExpanded(node, flex: 1),
  );
});
```

### More about edits

The [edit example](../examples/edit_reading_list.dart) is a complete script that adds a page and a button that opens it.

We tested these edits on a project built on our own computer. Changing a text and the edit example were also pushed to a live test project (2026-12-23).

- To point an agent at one widget, right-click it in the FlutterFlow editor and choose **Copy AI Selector**, then paste the result into the chat ([docs](https://docs.flutterflow.io/flutterflow-cli/build)).
- Every widget has a hidden ID, called a key. Keys can change when a page is rebuilt. Read them again after a push that changes the structure.
- To duplicate a widget in a raw edit (a script that changes the project data directly with `app.raw`), use `cloneNode(node, project: project)`. A plain `deepCopy()` keeps the old keys, and validation refuses two widgets with the same key.
