# Supabase

Supabase is a database service with sign-in. It is a choice instead of Firebase. Start with the short safety list in [state, actions and data](state-actions-and-data.md#supabase).

How this page was checked (2026-12-24):

- **The database rules:** run on a Postgres 17 database on our own computer that imitates Supabase's roles. Nine checks passed. With the rules switched off, six of them failed, as they should.
- **The script:** passed a dry run with SDK 0.0.41+1, with a made-up address and key. It was not pushed, and it never talked to a real Supabase project.
- **Everything else** comes from the Supabase and FlutterFlow docs, linked next to it.

## The order

1. The user makes a Supabase project and creates the table with its rules (next section).
2. Connect it. There are two ways, and you use only one. The script below makes the connection itself, and its dry run passed. Or the user connects it in FlutterFlow under **Settings & Integrations > Supabase**, with **Connect with Supabase OAuth** ([docs](https://docs.flutterflow.io/integrations/supabase/setup)). Supabase shows the database password only once, when it creates a project. The user keeps it. An agent never needs it. We have not tested building pages after this second way.
3. After every change of a table, click **Get Schema** there, so FlutterFlow knows the new columns.
4. Build the pages.
5. Test signed out, as one user and as a second user.

## A table that only its owner can see

The user pastes this into the **SQL Editor** in Supabase. It changes the live database, so read it with them first. It uses Supabase's own sign-in: `auth.uid()` is the ID of the person who asks.

```sql
create table public.books (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null,
  finished boolean not null default false
);

alter table public.books enable row level security;
revoke all on table public.books from anon, authenticated;
grant select, insert, update, delete on table public.books to authenticated;

create policy "Read own books" on public.books
  for select to authenticated
  using ( (select auth.uid()) = user_id );

create policy "Add own books" on public.books
  for insert to authenticated
  with check ( (select auth.uid()) = user_id );

create policy "Change own books" on public.books
  for update to authenticated
  using ( (select auth.uid()) = user_id )
  with check ( (select auth.uid()) = user_id );

create policy "Delete own books" on public.books
  for delete to authenticated
  using ( (select auth.uid()) = user_id );
```

What the parts do ([docs](https://supabase.com/docs/guides/database/postgres/row-level-security)):

- **Two locks.** `grant` says which kind of user may touch the table at all. A *policy* says which rows. Set both. In older projects a new table starts with every right given to signed-out visitors too, and adding policies does not take that back. That is why the `revoke` line is there.
- **One policy for each thing a user may do.** An update also needs a policy for reading.
- **`with check`** looks at the row after the change, so a user cannot give a row to somebody else. In a rule for updates, Postgres uses the `using` part when `with check` is missing. We write both, so that everyone can see the rule.
- **`default auth.uid()`** fills in the user's ID, so the app does not send it.
- **`on delete cascade`** deletes the books when the user's account is deleted.

Do not run this for a table that already exists: the first line fails. For an existing table, first read its rules and rights, then change one thing at a time. `revoke all` can stop an app that already uses the table.

**A list that is empty without an error** usually means: rules are on, and no policy lets this user read. **An error with `42501` or `permission denied`** means that a `grant` is missing.

A *view* (a saved query that looks like a table) ignores these rules by default. In our test, a plain view showed one user's row to another user. A view made with `with (security_invoker = true)` did not.

## Show and add rows

This is for a project that has **no Supabase connection yet**. If the user already connected it in the editor, leave out `app.supabase(...)` and `app.table(...)`, run `refresh-context`, and use the table's name from the generated `flutterflow_project.dart`. We have not tested that second way.

```dart
app.supabase(
  url: 'https://<project-ref>.supabase.co',
  publishableKey: 'sb_publishable_...',
  connectedProjectId: '<project-ref>',
  connectedProjectName: 'Books',
  connectedRegion: 'eu-central-1',
);

final books = app.table(
  'books',
  description: 'One row per book.',
  fields: {
    'id': const PostgresTableField(string,
        postgresType: 'uuid', isPrimaryKey: true, hasDefault: true),
    'user_id': const PostgresTableField(string,
        postgresType: 'uuid', hasDefault: true),
    'title': const PostgresTableField(string, postgresType: 'text'),
    'finished': const PostgresTableField(bool_,
        postgresType: 'bool', hasDefault: true),
  },
);

app.ensurePage(
  'CloudBooksPage',
  route: '/cloud-books',
  state: {'books': listOf(books), 'ready': bool_.withDefault(false)},
  onLoad: [
    PostgresQuery(
      books,
      outputAs: 'loadedBooks',
      query: PostgresQuerySpec(
        orderBys: const [PostgresOrderBy('title')],
        limit: 20,
      ),
    ),
    SetState('books', ActionOutput('loadedBooks')),
    SetState('ready', true),
  ],
  body: Scaffold(
    body: Column(
      spacing: 12,
      padding: 16,
      children: [
        Text('Loading...', name: 'LoadingText', visible: Not(State('ready'))),
        Container(
          name: 'EmptyBox',
          visible: State('ready'),
          child: Text(
            'No books yet',
            name: 'EmptyText',
            visible: Equals(Count(State('books')), 0),
          ),
        ),
        Expanded(
          ListView(
            source: State('books'),
            spacing: 8,
            itemBuilder: (item) => Text(item['title']),
          ),
        ),
        TextField(name: 'TitleField', label: 'Book title'),
        Button(
          'Add',
          name: 'AddCloudBook',
          width: double.infinity,
          height: 48,
          onTap: [
            PostgresCreate(books, fields: {
              'title': WidgetState('TitleField', WidgetStateProperty.text),
            }),
            ClearTextField('TitleField'),
            PostgresQuery(
              books,
              outputAs: 'booksAfterAdd',
              query: PostgresQuerySpec(
                orderBys: const [PostgresOrderBy('title')],
                limit: 20,
              ),
            ),
            SetState('books', ActionOutput('booksAfterAdd')),
          ],
        ),
      ],
    ),
  ),
);
```

- `<project-ref>` is the first part of the project's address. The publishable key is made to be inside an app. The secret key, or the older `service_role` key, never goes into a script or into FlutterFlow.
- The names and types of the columns must be the same as in the database.
- This example saves an empty title too. Put the field in a `Form`, as in [keyboard and forms](keyboard-and-forms.md). We have not tested what the user sees when saving or loading fails, for example without internet.
- The list loads when the page opens and again after **Add**. It does not change by itself when somebody else adds a row.
- `limit: 20` shows the first 20 books only. Keep a limit. For longer lists, the FlutterFlow editor has **Infinite Scroll** on a database list. The table needs a primary key, and the list must be sorted by it ([docs](https://docs.flutterflow.io/resources/backend-query/query-collection/)).
- The **Add** button does not send `user_id`, because the database fills it in. This works only for a signed-in user.
- Supabase sign-in is a separate setup in FlutterFlow and needs its own `users` table ([docs](https://docs.flutterflow.io/integrations/authentication/supabase/initial-setup)). Without it every request comes from a signed-out visitor, and the rules above refuse it.
- **The `users` table holds names and email addresses, so it needs rules too.** Switch on row level security for it, and give it the same `revoke`, `grant` and policies as `books`. Compare `(select auth.uid())` with the column that holds the user's ID. Never keep a role or "has paid" there, because users can change their own row. We ran these rules on the same local database: a user could read, change and delete only their own row, and a signed-out visitor nothing. Not tested in a real Supabase project.

## Keys

| Key | Where it may be |
|---|---|
| `sb_publishable_...` | In the app. Anyone can read it there, so the rules above must protect the data. |
| `sb_secret_...` | Only on a server, such as a Supabase Edge Function. It skips the rules. |
| `anon` and `service_role`, long texts that start with `eyJ` | The older pair for the same two jobs. Supabase plans to retire them in early 2027. |

Source: [Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys), read 2026-12-24.

FlutterFlow's page about the manual setup still talks about the *anon key*. That way is meant for a Supabase that you host yourself. With OAuth you do not copy a key.

## Before real users

- Test every table signed out, as one user and as a second user. The second one must not read, change or delete anything of the first one.
- FlutterFlow's docs say that you can leave the rules off while you start. Do not do that in a project with real people's data, and switch them on before you share the app.
- Supabase shows warnings about missing rules in its own dashboard, under **Advisors** ([docs](https://supabase.com/docs/guides/observability/advisors)). We did not test how complete they are.
