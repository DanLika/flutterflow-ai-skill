# Tabs, an introduction and search

Three parts that many apps have.

How this page was checked: the tabs and the introduction below were pushed to a test project with SDK 0.0.41+1 and used in Chrome, also after a refresh and with the Back button (2026-12-24). Earlier versions of them, and a page with the same search, were used on an Android phone. The final tabs and introduction were not tried on a phone.

## Tabs

```dart
app.ensurePage(
  'TabsPage',
  route: '/tabs',
  body: Scaffold(
    body: Column(
      children: [
        Expanded(
          TabBar(
            name: 'BookTabs',
            style: TabBarStyle.indicator,
            indicatorColor: Colors.primary,
            labelColor: Colors.primaryText,
            unselectedLabelColor: Colors.secondaryText,
            tabs: [
              TabItem(
                'To read',
                Column(
                  padding: 16,
                  scrollable: true,
                  children: [Text('Books you still want to read')],
                ),
              ),
              TabItem(
                'Finished',
                Column(
                  padding: 16,
                  scrollable: true,
                  children: [Text('Books you have finished')],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  ),
);
```

- **Set the style and the three colours.** Without them, both labels in our test had the same blue and there was no line, so nobody could see which tab was open. With the colours alone there was still no line: `indicatorColor` does nothing without `style: TabBarStyle.indicator`.
- Put the `TabBar` in an `Expanded`, so it knows how high it may be.
- Each tab scrolls by itself. What a tab shows is made again when the user comes back to it, unless you add `keepTabStateAlive: true`. We have not tested that option.
- Two to four short names fit on a phone. For the main parts of an app, use the [bottom navigation](pages-and-components.md#the-usual-parts-of-a-first-app).

## An introduction that is shown once

```dart
app.state('introSeen', bool_.withDefault(false), persisted: true);

DslWidget introCard(String title, String text) => Column(
  padding: 24,
  spacing: 12,
  mainAxis: MainAxis.center,
  children: [Text(title, style: Styles.headlineMedium), Text(text)],
);

app.ensurePage(
  'IntroPage',
  route: '/intro',
  onLoad: [UpdateAppState.set('introSeen', true)],
  body: Scaffold(
    body: Column(
      children: [
        Expanded(
          PageView(
            name: 'IntroPages',
            children: [
              introCard('Your books', 'Keep a list of what you want to read.'),
              introCard('Tick them off', 'Mark a book when you finish it.'),
            ],
          ),
        ),
        Container(
          padding: 16,
          child: Button(
            'Start',
            name: 'StartButton',
            width: double.infinity,
            height: 48,
            onTap: const NavigateBack(navigateToRootPageOnFailure: true),
          ),
        ),
      ],
    ),
  ),
);

app.ensurePage(
  'StartPage',
  route: '/start',
  isInitial: true,
  onLoad: [
    If(
      Equals(AppState('introSeen'), false),
      then: [Navigate('IntroPage')],
    ),
  ],
  body: Scaffold(
    body: Column(padding: 16, children: [Text('Welcome back')]),
  ),
);
```

- `isInitial: true` makes this the page that opens first. Without it, a new app opens its old `HomePage`, and nobody sees the introduction.
- `persisted: true` saves the answer on the phone, so the introduction does not come back the next time.
- The introduction opens on top of the start page, and **Start** goes back to it. Do not use `Navigate('StartPage')` there: it makes a second start page, and the Back button shows the first one again. `navigateToRootPageOnFailure` is for the web: after a refresh there is no page to go back to, so the app opens its first page.
- `introSeen` is saved when the introduction opens, not with the **Start** button. A page in the bottom menu runs its `onLoad` again after every change of tab. Somebody who left with the Back button would then get the introduction again and again.
- The Start button is on every card, so nobody has to swipe through all of them.
- Keep it to two or three cards. Do not ask for permissions here. Ask when the user needs the camera or the location.
- If the start page is already in the project, do not declare it again. Add the `If` to the page load of the page that opens first, as in [change an existing page](pages-and-components.md#change-an-existing-page).

## Search in a list

This filters a list that is already on the phone.

```dart
app.state('names', listOf(string), persisted: true);

final matchingNames = app.customFunction(
  'matchingNames',
  args: {'names': listOf(string), 'typed': string},
  returns: listOf(string),
  description: 'The names that contain the typed text.',
  code: '''
final t = (typed ?? '').trim().toLowerCase();
return (names ?? []).where((n) => n.toLowerCase().contains(t)).toList();
''',
);

app.ensurePage(
  'NameSearchPage',
  route: '/name-search',
  state: {'typed': string.withDefault('')},
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      children: [
        TextField(
          name: 'SearchField',
          label: 'Search',
          prefixIcon: 'search',
          onChanged: SetState('typed', const TextValue()),
        ),
        Expanded(
          ListView(
            name: 'NameList',
            source: CustomFunction(
              matchingNames,
              args: {'names': AppState('names'), 'typed': State('typed')},
            ),
            spacing: 12,
            itemBuilder: (item) => Text(item),
          ),
        ),
      ],
    ),
  ),
);
```

- The list changes about two seconds after the last letter. That is FlutterFlow's normal waiting time for `onChanged`. You can make it shorter in the editor, in the settings of the text field, or [with a script](silent-traps.md#typing-changes-something-after-two-seconds).
- **Do not delete by position in a filtered list.** The first row on the screen can be the fourth name in the real list, so `removeAtIndex` with `item.index` would delete the wrong one. Delete by an ID, as in [from a list to one item](from-a-list-to-one-item.md). Delete by value only when two rows can never be equal.
- A list in the state cannot get start values with `withDefault([...])`. The dry run stops with `Default values are not supported for type ListType`. Add them with actions when the page loads.
