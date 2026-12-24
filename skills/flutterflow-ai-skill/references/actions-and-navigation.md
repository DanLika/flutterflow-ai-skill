# Actions and moving between pages

With this page you can build a button that does several things in order, opens another page, does not run twice, and tells the user when something goes wrong.

How this page was checked: on 2026-12-24 we used the examples in a test app in Chrome, with made-up answers from the server. We also read the code that FlutterFlow made. Where it says "from experience, not tested again", try it in your own app first.

The basics are on other pages: [state, actions and data](state-actions-and-data.md#actions) for page state, app state and simple lists of actions, and [tabs, an introduction and search](tabs-intro-and-search.md#an-introduction-that-is-shown-once) for a page that opens only once.

## Two pages, a parameter and a step that can fail

The first page opens the second one and tells it which book was chosen. The second page asks a server, then goes back. If the server does not answer, the user stays there and reads why. Open Library stands in for your own server here, and nothing is really reserved.

```dart
final askLibrary = Endpoint.get(
  'AskLibrary',
  'https://openlibrary.org/search.json?q=[q]&limit=1&fields=title',
  variables: {'q': string},
);
app.api(askLibrary);

DslWidget wideButton(String text, String name, Object onTap, {Object? disabled}) =>
    Button(text, name: name, width: double.infinity, height: 48,
        disabled: disabled, onTap: onTap);

app.ensurePage(
  'ShelfPage',
  route: '/shelf',
  body: Scaffold(
    body: Column(padding: 16, spacing: 12, children: [
      Text('Which book?', style: Styles.headlineMedium),
      for (final title in ['Emma', 'Dracula'])
        wideButton(title, 'Open${title}Button',
            Navigate('ReservePage', params: {'title': title})),
    ]),
  ),
);

app.ensurePage(
  'ReservePage',
  route: '/reserve',
  params: {'title': string.withDefault('')},
  state: {'busy': bool_.withDefault(false), 'problem': string.withDefault('')},
  body: Scaffold(
    body: Column(padding: 16, spacing: 12, children: [
      Text(PageParam('title'), style: Styles.headlineMedium),
      Text(State('problem'), name: 'ProblemText', color: Colors.error,
          visible: Not(Equals(State('problem'), ''))),
      wideButton('Reserve', 'ReserveButton',
        disabled: Equals(State('busy'), true),
        If(
          Equals(State('busy'), false),
          then: [
            SetState('busy', true),
            SetState('problem', ''),
            ApiCall(
              askLibrary,
              params: {'q': PageParam('title')},
              onSuccess: (res) =>
                  [const NavigateBack(navigateToRootPageOnFailure: true)],
              onFailure: [
                SetState('problem', 'That did not work. Please try again.'),
                SetState('busy', false),
              ],
            ),
          ],
        ),
      ),
      wideButton('Back', 'BackButton',
          const NavigateBack(navigateToRootPageOnFailure: true)),
    ]),
  ),
);
```

- **Back always works,** also while the app waits. A server that never answers must not lock the user in. Going back does not cancel the request, so the book can still be reserved.
- **To see the error,** open the second page, turn off the internet and tap **Reserve**.
- **`params` appears twice.** The second page declares `title`. `Navigate` fills it in. A name that the page does not have stops the script with `Unknown parameter`. The titles here are single words. Typed text needs one more step, see [typed text can break an address](data-from-an-api.md#typed-text-can-break-an-address).

## The order of actions

Actions in a list run from top to bottom. Each one waits until the one before it is finished ([docs](https://docs.flutterflow.io/resources/functions/action-flow-editor/)). Some details matter:

- **`Navigate` does not wait for the user to come back.** Actions after it run while the new page opens. Put `Navigate` last.
- **`NonBlocking(...)`** around an action starts it and goes on at once. Use it only when the next step does not need the result.
- **`Terminate()`** ends the chain. It is useful in a check: `then: [Snackbar('Enter a title.'), Terminate()]`.
- **After an `ApiCall` with `onSuccess:` or `onFailure:`,** the next action in the same list runs only when the call worked. Put anything that must happen after an error inside `onFailure:`.

## Several `If` steps in a row

Each `If` is checked by itself. What comes after an `If` runs whether its answer was yes or no:

```dart
final checks = <DslAction>[
  If(Equals(AppState('soundOn'), true), then: [const HapticFeedback()]),
  If(Equals(AppState('tipsOn'), true), then: [Snackbar('Books are saved.')]),
  Navigate('ShelfPage'), // always runs
];
```

- **Older scripts can behave differently.** Before SDK 0.0.41+1, the steps after an `If` without `orElse:` ran only when the answer was yes. A project pushed by an older version keeps the old shape until that list of actions is written again. In such a project, test the "no" answer too.
- **A later `If` sees changes made by an earlier one.** If the first sets a value and the second checks it, both can run. When only one may run, use `orElse:`, or `Switch` with a list of `SwitchCase`. The first match wins.

## When a page opens

`onLoad:` runs when the page is made, just after it is first drawn ([docs](https://docs.flutterflow.io/resources/ui/pages/page-lifecycle)).

| What happens | Does `onLoad` run? |
|---|---|
| `Navigate` opens the page | Yes, every time, because it is a new copy |
| The user comes **back** to it from a later page | No. The page was still there, underneath |

So do not count on `onLoad` to show fresh data after Back. Keep a value that changes on another page in app state, or show it with a live database query. For a page that exists already, `app.editPageOnLoad(ff.Pages.shelfPage, [...])` sets the actions. It **replaces** all page load actions that are there, so include the ones you want to keep.

## Which way to move

| You want | Use |
|---|---|
| Open a page, Back returns here | `Navigate('ReservePage')` |
| Go to where the user came from | `NavigateBack(navigateToRootPageOnFailure: true)` |
| Open a page with no way back, for example after signing in or finishing an order | `Navigate('ShelfPage', allowBack: false)` |
| Open a page in place of this one, and keep the earlier pages | `Navigate('ReservePage', replaceRoute: true)` |

- **`replaceRoute` needs an earlier page.** It first closes this page, then opens the new one. If this is the only open page, for example after opening a link, it cannot be closed and stays underneath. Use `allowBack: false` when nobody may return.
- **The Back button of Android** has its own setting. The docs say that Allow Back Navigation does not change it, and that you turn on **Disable Android Back Button** on the page that opens ([docs](https://docs.flutterflow.io/actions/actions/navigation/navigate)). Try it on a phone.

### Two pages that link to each other

A book page has a link to its author, and the author page has links to the books. With a plain `Navigate`, each link opens one more page on top of the others. After a few links, Back goes through all of them, one by one.

Decide what Back should do here. If it should leave the book and the author together, let these links replace the page. Use the name of your own page:

```dart
final toAuthor = Button(
  'About the author',
  name: 'ToAuthorButton', width: double.infinity, height: 48,
  onTap: Navigate('AuthorPage', replaceRoute: true),
);
```

A button that only means "back" needs no page name. Use `NavigateBack(navigateToRootPageOnFailure: true)`.

**Check:** follow the links for a while, then press Back and count the pages you see.

## Page parameters

- **A plain type is required:** `params: {'title': string}`. If a page opens it without the value, FlutterFlow shows an error ([docs](https://docs.flutterflow.io/concepts/navigation/passing-data)).
- **Give a default** with `string.withDefault('')`, or write `PageParameter(string, optional: true)`. Do this when you add a parameter to a page that other pages already open.
- **A parameter is a copy from the moment of opening.** It does not change when the original changes. For something that can change, pass its ID and load it on the new page.

## Waiting and timers

`Wait(2000)` pauses this list for two seconds. The number is in milliseconds. Do not use it to guess how long a server needs. Use `onSuccess:` for that. **A wait does not stop when the user leaves the page.** After the time is over, the next action still runs. Give every `Loop` an end. So check after the wait whether the next step still makes sense. This one shows a hint only when no answer was given:

```dart
final hintOnLoad = <DslAction>[
  const Wait(10000),
  If(
    Equals(State('answered'), false),
    then: [SetState('hint', 'Look at the first letter.')],
  ),
];
```

Give the page `state: {'answered': bool_.withDefault(false), 'hint': string.withDefault('')}` and `onLoad: hintOnLoad`. The answer button sets `answered` to `true`.

- **Do not open a page after a wait** unless you have tested what happens when the user has already gone somewhere else. A slow answer from a server has the same problem: `onSuccess:` can still run after the user has left. If the page was closed, opening another page from there gives an error in the log. If it is still open underneath, the user is suddenly pulled to another page.
- **Something that repeats:** `StartPeriodic` starts a repeating timer and `StopPeriodic` stops it. FlutterFlow's docs say to stop it yourself ([docs](https://docs.flutterflow.io/resources/time-based-logic/periodic-action/)). A script can stop only a timer that it started earlier in the **same** list. To stop it when the page closes, add **Stop Periodic Action** under **On Dispose** in the editor. A small [custom widget](custom-code.md#custom-widget) that cancels its own timer in `dispose()` is another way.

## Double taps and errors

Two quick taps can send an order twice. The example above prevents that on **Reserve**, and shows the error:

1. `If(Equals(State('busy'), false), ...)` ignores a second tap that comes before the button is drawn again.
2. `disabled: Equals(State('busy'), true)` shows that the button is off. It must be a condition. A plain `true` is refused.
3. `onFailure:` shows the error on the same page and sets `busy` back to `false`, so the user can try again. Forget that, and the button is off for good. After a success `busy` stays `true`, because the page is closing.
4. The app moves on only inside `onSuccess:`.

For a payment or an order, the server must also refuse the same order twice. The app alone cannot promise that. [Data from an API](data-from-an-api.md#search-with-every-state) shows loading, empty and error together.

## Before you say it is done

Try this in the running app, not only in the dry run. Tap every button twice, quickly. Go forward and back three times, then press Back until the end. Turn off the internet and try each step that needs it. Leave a page with a timer early, and wait. In a web browser, refresh the second page and press your Back button.
