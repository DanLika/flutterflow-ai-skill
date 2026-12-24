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

Read them with `State('showTip')` and `AppState('books')`. Actions run one after another, so an action that reads `State('showTip')` after a `SetState` in the same list gets the new value. Change page state with `SetState('showTip', false)`, and app state with `UpdateAppState.set`, `addToList`, `updateItemAtIndex` or `removeAtIndex`.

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
      NavigateBack(navigateToRootPageOnFailure: true),
    ],
    orElse: Snackbar('Enter a title first.'),
  ),
],
```

- Give the text field a `name:`. `WidgetState` and `ClearTextField` find it by that name.
- `NavigateBack()` without the setting above stops with an error when there is no earlier page, for example after a reload in a web browser.
- Look at every `Snackbar` in light mode. In our test app, the one from the first push had a transparent background and white text, so nobody could read it. If that happens, set its background colour in FlutterFlow. For a missing input, a form with a required field shows its message under the field, as in the [example app](../examples/reading_list.dart).
- Put a delete or other permanent action in the `onConfirm:` of a `ConfirmDialog`.
- An action that fetches something needs an `outputAs:` name. Later steps read it with `ActionOutput('thatName')`. Use a different name for every action.
- Plan for failure. An API call has `onSuccess:` and `onFailure:`. If you show a loading state, turn it off in both. Do not repeat a failed call in an endless loop. Try at most two more times, with a pause, then show an error. Do not start a paid call every time the page redraws.

## Firebase (Firestore)

```dart
final books = app.collection(
  'Book',
  fields: {'title': string, 'finished': bool_},
  description: 'Books on the shared shelf.',
);
```

This part of the script compiles. The full check stops with `Project uses Firestore but Firebase config files are not uploaded` until Firebase is set up in the project. For sign-in, a private list and a tested rule, see [sign-in and private data](sign-in-and-private-data.md).

Create a document with `FirestoreCreate(books, fields: {...})`. Load documents with `FirestoreQuery(books, limit: 20, outputAs: 'loadedBooks')`. Always set a limit. `FirestoreDelete(reference)` deletes one document. To delete many, use a custom action, as in [deleting an account](deleting-an-account.md).

**Check the rules before real users arrive.** In FlutterFlow, a new collection starts with *create* and *read* open to everyone ([docs](https://docs.flutterflow.io/integrations/database/cloud-firestore/firestore-rules)). That includes people who are not signed in. On our live test project, the generated rules for a collection made by a script were open for *update* and *delete* too (2026-12-23). For private data, set the rule so that only its owner can read, change and delete a document, and nobody can create one in another person's name. A tested rule is in [sign-in and private data](sign-in-and-private-data.md#the-rule-that-protects-the-data).

> Rules work only after they are deployed to Firebase. Pushing the project does not deploy them. First find out where this project's rules live.
> - **Only in FlutterFlow:** show the user the rules, make sure no private collection is open to everyone, read the changes in the Deploy dialog, and let the user press Deploy. An agent may also have a tool called `ops.request`, which asks for the same deploy. A person must approve it in FlutterFlow. Do not use it before the user has read the rules.
> - **Written by hand (Firebase console, a file or a repository):** do not deploy the rules from FlutterFlow. That can remove the hand-written blocks of collections that FlutterFlow knows, and a Storage deploy can replace the whole file. For each of those collections, tick **Exclude** in the FlutterFlow Firestore rules ([docs](https://docs.flutterflow.io/integrations/database/cloud-firestore/firestore-rules)). For Storage rules that you wrote by hand, turn on **Manage Outside of FlutterFlow Studio** in the Firebase settings ([docs](https://docs.flutterflow.io/integrations/firebase-storage/storage-rules)). We tested **Exclude** with one collection (2026-12-24): the Deploy dialog showed the hand-written block, and the live rules were the same after the deploy. We have not tested the Storage option. Ask the user, then deploy only the rules from the place where they live, for example `firebase deploy --only firestore:rules --project <firebase-project-id>` in the folder that holds your own rules file. This replaces the whole live file. So save a copy of the live rules first, tell the user the Firebase project ID, and wait for a yes. Without `--project`, the command uses the project that was chosen last, which can be the wrong one. Never do it in `generated_code/firebase`: the file there is FlutterFlow's version. Never run a plain `firebase deploy`, because it can also send functions. Do not run `flutterflow deploy-firebase` either. It runs a plain `firebase deploy` with FlutterFlow's version of the rules, and FlutterFlow does not ask for an approval first.
> - **Not sure:** save a copy of the live rules first, then ask the user.
>
> After every deploy, read the live rules back and test them signed out and as a second user.

## Supabase

A table with rules, step by step, and a page that uses it: [Supabase](supabase.md). The short safety list:

- Turn on Row Level Security (RLS) for every table the app can reach. Then add a policy for each thing a user may do ([docs](https://supabase.com/docs/guides/database/postgres/row-level-security)).
- A policy is not enough in these cases ([docs](https://supabase.com/docs/guides/database/postgres/row-level-security)). A database **view** skips the policies of its table by default, so it can show every row. Create it with `security_invoker = true` (Postgres 15 or newer), or keep it away from the app. A database **function** marked `security definer` runs with the rights of its creator and can skip the policies too. Keep it out of the schemas that the API exposes. Also take away the table permissions (*grants*) that signed-out users do not need. We have not tested this part.
- Only the project URL and the public key belong in the app. Use the *publishable* key, which starts with `sb_publishable_`. The older *anon* key does the same job, but Supabase is retiring it ([docs](https://supabase.com/docs/guides/api/api-keys)). Never put the secret key, or the older `service_role` key, in a FlutterFlow project.
- After you change a table in Supabase, use **Get Schema** in FlutterFlow, so both sides agree ([docs](https://docs.flutterflow.io/integrations/supabase/setup)).

Hiding a button is not security. Anyone can call the database without your app, so the rule has to be in the database.

## API keys

Everything inside an app can be read by someone who has the app. Keep private keys on a server.

A FlutterFlow API call marked *private* runs in a Cloud Function, which is code on a server, but the key is only safe if the app never sends it. A key that comes from app state, a page or Remote Config (settings that Firebase sends to the app) is still exposed ([docs](https://docs.flutterflow.io/troubleshooting/api/securing-your-api-keys-in-private-api-calls)). The key can also be written in the exported function files, such as those in `generated_code/firebase/functions/` ([docs](https://docs.flutterflow.io/testing/dev-environments)). If the project has a private API call, do not open, print or share them. Cloud Functions need Firebase's Blaze plan, which charges by use. Do not turn on Blaze or deploy a function yourself. Tell the user first, and suggest a budget alert. An alert warns, it does not stop the charges. More about costs, and an example: [Cloud Functions](cloud-functions.md).

For integrations such as Stripe or RevenueCat, a script can name a stored secret with `secretRef('MY_KEY')`, so the key itself is not in the file. This keeps the key out of the script only. The CLI copies the value into the settings of the integration, and it may end up in the app. For RevenueCat, use only the public app keys, never a secret key. The user stores the secret in FlutterFlow, under **App Settings > Dev Environments**, as a private value ([docs](https://docs.flutterflow.io/testing/dev-environments)). Do not give the key to the agent. We have not tested this. `flutterflow ai docs integrations` shows the script part. Use test keys and test cards while you build. Never make a live payment, refund or subscription, and never repeat a payment automatically. Switching to live keys is the user's own step.
