# Lists and images

How this page was checked: the snippets were pushed to a test project with SDK 0.0.41+1, and the exported app was used in Chrome in light and dark mode (2026-12-24). It was also used on an iPhone simulator, and as a release build on an Android phone. It was not tried on a real iPhone.

## A list with add, delete and an empty text

```dart
app.ensurePage(
  'NamesPage',
  route: '/names',
  state: {'names': listOf(string)},
  body: Scaffold(
    body: Column(
      spacing: 12,
      padding: 16,
      children: [
        Text(
          'Nothing here yet',
          name: 'EmptyText',
          visible: Equals(Count(State('names')), 0),
        ),
        Expanded(
          ListView(
            source: State('names'),
            spacing: 8,
            itemBuilder: (item) => Row(
              spacing: 8,
              children: [
                Expanded(Text(item)),
                IconButton(
                  'delete',
                  name: 'DeleteButton',
                  onTap: SetState.removeAtIndex('names', item.index),
                ),
              ],
            ),
          ),
        ),
        TextField(name: 'NameField', label: 'Name'),
        Button(
          'Add',
          name: 'AddButton',
          width: double.infinity,
          height: 48,
          onTap: [
            SetState.addToList(
              'names',
              WidgetState('NameField', WidgetStateProperty.text),
            ),
            ClearTextField('NameField'),
          ],
        ),
      ],
    ),
  ),
);
```

- **Delete by position** with `item.index`, as above. This is right only when the list shows everything in the saved order. With a search, a filter or another order, [use an ID](from-a-list-to-one-item.md). We deleted the middle one of three rows, and the right one disappeared. Deleting by value can hit the wrong row when two rows are equal.
- **Page state is gone when the page closes.** To keep the list, use app state with `persisted: true` and `UpdateAppState.removeAtIndex(...)`, or a database.
- **Ask first** when the user cannot get the row back. See [sheets and dialogs](sheets-and-dialogs.md#ask-before-you-delete).
- **An empty name can be added here.** Put the field in a `Form` with `required: true`, as in [keyboard and forms](keyboard-and-forms.md). That page also has [a full example](keyboard-and-forms.md#a-field-that-may-stay-empty-with-a-list-on-the-same-page) with two fields, a list and a delete button that asks first.
- The delete button in our export was 40 x 40 pixels and had no name for a screen reader (a program that reads the screen aloud). Add a label in the editor under **Accessibility** ([docs](https://docs.flutterflow.io/concepts/accessibility)).

## Four states of every list

A list from a database or an API has more than one look. Plan all four:

| State | Show |
|---|---|
| Loading | A short text or a loading circle |
| Empty | What this list is for, and a button to add the first item |
| Error | What went wrong, and a button to try again |
| Full | The rows |

An error that looks like an empty list is the worst case, because the user thinks that the data is gone.

## Long lists

- Load a part at a time, such as `limit: 20`.
- Use a `ListView`, not a `Column` with many children. A `ListView` builds only the rows near the screen.
- `ListView(shrinkWrap: true)` builds all rows at once. Use it only for a short list inside a page that scrolls.

## Images

```dart
Image(
  'https://example.com/cover.jpg',
  name: 'Cover',
  width: double.infinity,
  height: 160,
  fit: ImageFit.cover,
  borderRadius: 12,
)
```

- **Always set the height.** Without it the page jumps when the picture arrives.
- `ImageFit.cover` fills the box and cuts the edges. `ImageFit.contain` shows the whole picture and can leave empty bars. Use `contain` for logos.
- For a picture on the internet, the export of our test app used a package that keeps a copy on the phone, so it does not load each time.
- Upload small pictures. A photo straight from a phone is often many times larger than the box on the screen. It can also contain the place where it was taken, even after you make it smaller. See [photos without hidden details](photo-privacy.md).
- Use only pictures that you may use. A picture from a search result usually belongs to somebody.

### When a picture does not load

In the web version of our test app a wrong address left an empty gap, without a message. A debug build on the iPhone simulator showed a red cross in the box instead. Put something behind the picture:

```dart
Stack(
  name: 'PhotoBox',
  children: [
    Container(
      width: 80,
      height: 80,
      color: Colors.alternate,
      borderRadius: 12,
      child: Icon('menu_book'),
    ),
    Image(item['photo'], name: 'Photo', width: 80, height: 80, borderRadius: 12),
  ],
)
```

With a wrong address our test page now showed the box with the icon. `Colors.alternate` changes with light and dark mode.

### In a browser

A picture from another website may work on a phone and stay empty in the web version of the app. The other website has to allow it (*CORS*). Uploading the picture to your own project avoids this.
