# State, actions and data

## Where to keep a value

| Need | Use |
|---|---|
| Something only this page needs, such as an open menu | Page state |
| Something several pages need | App state |
| Something that must still be there after a restart | App state with `persisted: true` |
| Something other people or devices must see | A database |
| Text the user is typing right now | Read it from the field itself |

Do not keep passwords or private keys in app state.

```dart
app.page(
  'WelcomePage',
  route: '/',
  state: {'showTip': bool_.withDefault(true)},
  // ...
);

app.state('books', listOf(book), persisted: true);
```

Here `book` is a data type that the script declares first. See the [example app](../examples/reading_list.dart).

Read them with `State('showTip')` and `AppState('books')`. Change page state with `SetState('showTip', false)`, and app state with `UpdateAppState.set`, `addToList`, `updateItemAtIndex` or `removeAtIndex`.

## Actions

Actions in a list run in order. Check the input first, then save, then move on. Say something when the input is missing:

```dart
onTap: [
  If(
    Not(Equals(WidgetState('titleInput', WidgetStateProperty.text), '')),
    then: [
      UpdateAppState.addToList(
        'books',
        Struct(book, {
          'title': WidgetState('titleInput', WidgetStateProperty.text),
          'finished': false,
        }),
      ),
      ClearTextField('titleInput'),
      NavigateBack(),
    ],
    orElse: Snackbar('Enter a title first.'),
  ),
],
```

- Give the text field a `name:`. `WidgetState` and `ClearTextField` find it by that name.
- Put a delete or other permanent action in the `onConfirm:` of a `ConfirmDialog`.
- An action that fetches something needs an `outputAs:` name. Later steps read it with `ActionOutput('thatName')`. Use a different name for every action.
- Plan for failure. An API call has `onSuccess:` and `onFailure:`. If you show a loading state, turn it off in both.

## Firebase (Firestore)

```dart
final books = app.collection(
  'Book',
  fields: {'title': string, 'finished': bool_},
  description: 'Books on the shared shelf.',
);
```

This part of the script compiles. The full check stops with `Project uses Firestore but Firebase config files are not uploaded` until Firebase is set up in the project.

Create a document with `FirestoreCreate(books, fields: {...})`. Load documents with `FirestoreQuery(books, limit: 20, outputAs: 'loadedBooks')`. Always set a limit.

**Check the rules before real users arrive.** In FlutterFlow, a new collection starts with *create* and *read* open to everyone ([docs](https://docs.flutterflow.io/integrations/database/cloud-firestore/firestore-rules)). That includes people who are not signed in. For private data, set the rule so that only the person who created a document can read it.

> Rules work only after they are deployed to Firebase. Pushing the project does not deploy them. First find out where this project's rules live.
> - **Only in FlutterFlow:** show the user the rules, make sure no private collection is open to everyone, read the changes in the Deploy dialog, and let the user press Deploy.
> - **Written by hand (Firebase console, a file or a repository):** do not press Deploy in FlutterFlow. It can remove the hand-written blocks of collections that FlutterFlow knows, and a Storage deploy can replace the whole file. For each of those, and for Storage, turn on **exclude from rule generation**. Deploy from the place where the rules live.
> - **Not sure:** save a copy of the live rules first, then ask the user.
>
> After every deploy, read the live rules back and test them signed out and as a second user.

## Supabase

- Turn on Row Level Security (RLS) for every table the app can reach. Then add a policy for each thing a user may do ([docs](https://supabase.com/docs/guides/database/postgres/row-level-security)).
- Only the project URL and the public key belong in the app. That key is called *publishable* or *anon*. Never put the `service_role` or secret key in a FlutterFlow project.
- After you change a table in Supabase, use **Get Schema** in FlutterFlow, so both sides agree ([docs](https://docs.flutterflow.io/integrations/supabase/setup)).

Hiding a button is not security. Anyone can call the database without your app, so the rule has to be in the database.

## API keys

Everything inside an app can be read by someone who has the app. Keep private keys on a server.

A FlutterFlow API call marked *private* runs in a Cloud Function, which is code on a server, but the key is only safe if the app never sends it. A key that comes from app state, a page or Remote Config (settings that Firebase sends to the app) is still exposed ([docs](https://docs.flutterflow.io/troubleshooting/api/securing-your-api-keys-in-private-api-calls)).

For integrations such as Stripe or RevenueCat, a script can name a stored secret with `secretRef('MY_KEY')`, so the key itself is not in the file. `flutterflow ai docs integrations` explains how to store one.
