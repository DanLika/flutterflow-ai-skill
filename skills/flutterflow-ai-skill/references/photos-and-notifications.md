# Photos and notifications

Two things that many apps want. Choosing a photo costs nothing. Saving photos in Firebase and sending notifications need Firebase's **Blaze** plan with a payment card. Read [money first](cloud-functions.md#money-first) before you switch that on.

How this page was checked: choosing a photo was pushed to a test project and used in Chrome, with a photo and with no choice (2026-12-24, SDK 0.0.41+1). We did not try it on a phone. The other two parts passed only a dry run: no photo was saved and no message was sent.

## Choose a photo

```dart
final isChosen = app.customFunction(
  'isChosen',
  args: {'photo': uploadedFile},
  returns: bool_,
  description: 'Says whether there really is a photo.',
  code: 'return photo?.bytes?.isNotEmpty ?? false;',
);

app.ensurePage(
  'PhotoPage',
  route: '/photo',
  state: {'photo': uploadedFile, 'hasPhoto': bool_.withDefault(false)},
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      crossAxis: CrossAxis.start,
      children: [
        Button(
          'Choose a photo',
          name: 'ChooseButton',
          width: double.infinity,
          height: 48,
          onTap: [
            const UploadData(
              key: 'pickPhoto',
              actionName: 'pickPhoto',
              source: UploadSource.gallery,
              destination: UploadDestination.localFile,
            ),
            SetState('photo', const ActionResult.uploadedFile('pickPhoto')),
            SetState(
              'hasPhoto',
              CustomFunction(
                isChosen,
                args: {'photo': const ActionResult.uploadedFile('pickPhoto')},
              ),
            ),
          ],
        ),
        Text('No photo yet', visible: Not(State('hasPhoto'))),
        Text('Photo chosen', visible: State('hasPhoto')),
      ],
    ),
  ),
);
```

- **The next actions also run when somebody closes the window without choosing.** Our first version said "Photo chosen" then. That is why `isChosen` looks whether there is a photo.
- **Give every upload action in the project its own `actionName`.** Without it, a second one stops the dry run with `Name for Upload Data action on ... is not unique`.
- `localFile` keeps the photo in the open page only. It is gone when the page closes.
- To show the photo before it is saved, add an `Image` in the editor, set its type to **Uploaded File**, and take the value from the page state `photo`. The normal commands for a script can only show a picture from an address or from the project's files.
- The phone asks for permission to use the camera or the photos. Write in FlutterFlow, under **Settings & Integrations > Permissions**, why the app needs it. Apple rejects apps with an empty or vague reason.

## Save it in Firebase

Firebase Storage needs the Blaze plan, also for a small amount ([docs](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024)). The free amount exists only for files stored in three places in the United States: `us-central1`, `us-east1` and `us-west1`. Files stored in Europe can cost money from the first one. You choose the place once, so check the price before. This part passed only a dry run.

The app needs sign-in first, with a document for each user: `autoCreateUserDocument: true` and `userCollectionName: 'users'` in `app.firebaseAuth` ([sign-in](sign-in-and-private-data.md)). Without them, the script stops with `requires Firebase auth with a configured user document collection`.

```dart
final users = app.collection(
  'users',
  fields: {
    'email': string,
    'display_name': string,
    'photo_url': imagePath,
    'uid': string,
    'created_time': dateTime,
    'phone_number': string,
  },
  description: 'One document for each user.',
);

app.ensurePage(
  'ProfilePhotoPage',
  route: '/profile-photo',
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      children: [
        Image(
          const AuthUser(AuthUserField.photoUrl),
          name: 'ProfilePhoto',
          width: 96,
          height: 96,
          borderRadius: 48,
        ),
        Button(
          'Change photo',
          name: 'ChangePhotoButton',
          width: double.infinity,
          height: 48,
          onTap: [
            const UploadData(
              key: 'uploadPhoto',
              actionName: 'uploadPhoto',
              source: UploadSource.gallery,
              destination: UploadDestination.firebase,
            ),
            If(
              Not(Equals(const ActionResult.uploadUrl('uploadPhoto'), '')),
              then: [
                FirestoreUpdate(
                  const AuthUser(AuthUserField.documentReference),
                  collection: users,
                  fields: {'photo_url': const ActionResult.uploadUrl('uploadPhoto')},
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ),
);

app.raw((project) {
  setPageRequiresAuth(project, pageName: 'ProfilePhotoPage', requiresAuth: true);
  final id = project.backend.collections.entries
      .singleWhere((e) => e.value.identifier.name == 'users')
      .key;
  final rules = project.backend.ensureFirestore().ensureRules().collectionRules;
  rules[id] = (rules[id]?.deepCopy() ?? CollectionRules())..isExcluded = true;
});
```

- **A photo can contain the place where it was taken.** This example uploads the original file. If other people can open the photos, first make a [clean copy](photo-privacy.md).
- **The `users` collection holds email addresses and phone numbers.** The last part of the script closes it, so FlutterFlow never makes a rule that opens it to everybody. It needs the import from [close the page and the open rule](sign-in-and-private-data.md#close-the-page-and-the-open-rule). Then the user must publish the `users` part of [the rule that protects the data](sign-in-and-private-data.md#the-rule-that-protects-the-data). Without it, Firebase refuses to read and save these documents.
- **The `If` is important.** Without it, somebody who opens the window and closes it again would save an empty address, and their old photo would be gone from the profile.
- `users` is the collection with one document for each user. FlutterFlow wants these six fields in it: `email`, `display_name`, `photo_url`, `uid`, `created_time` and `phone_number`, and `photo_url` must have the type `imagePath`. The dry run names what is missing. If the project already has the collection, use it and do not declare it again.
- Set a maximum width, height and quality in the editor, in the settings of the upload action. A photo from a phone can be many megabytes, and every view costs data.
- **Uploaded photos are public at first.** Storage has rules of its own, separate from the Firestore rules. The ones FlutterFlow made for our test project let everybody read the files of all users, also without signing in. For private photos, switch on **Make Users Uploads Private**, look at the rules, and let the user deploy them ([docs](https://docs.flutterflow.io/integrations/firebase-storage/storage-rules)). Then try to open a photo while signed out. If somebody wrote Storage rules by hand, do not deploy from FlutterFlow, because that can replace the whole file. Read [how rules are deployed](state-actions-and-data.md#firebase-firestore) first.
- Also with private rules, somebody who has the full address of a file can often open it. Do not use this for passports or medical papers.
- An old photo stays in Storage after the user chooses a new one, and also after the account is deleted, unless you delete it.
- With Supabase, use `UploadDestination.supabase`. We did not test it. See [Supabase](supabase.md).

## Notifications

A message on the phone while the app is closed. We only did a dry run. No message was sent.

You need: email or another sign-in with Firebase, a `users` collection with the six fields above, the Blaze plan, and for iPhone the paid Apple Developer Program. FlutterFlow puts two or more functions into your Firebase project for this ([docs](https://docs.flutterflow.io/concepts/notifications/push-notifications)).

1. In a script: `app.ensurePushNotifications();`, or in the editor under **Settings & Integrations > Push Notifications**.
2. For iPhone: make an *APNs key* in the Apple developer account and upload it in the Firebase console, under **Cloud Messaging**. The key can send messages in the name of your app. Never put it into the project folder, a chat or git.
3. Press **Deploy** in FlutterFlow. This is the step that needs the paid plan. The user does it, not an agent.
4. FlutterFlow asks for permission at the first start, unless you change that. To ask later, switch **Automatically Prompt Users for Permission** off in the same settings, write the text for the permission, and add the action **Request Permission** where it makes sense. Do this in the editor. In our dry run the script alone was refused: `project is missing required push notification permission`.
5. Send one test message, only to your own account, from the same page in FlutterFlow. **Without a user in the target field, the message goes to everybody.**

Good manners, and rules of the stores:

- Ask for permission when the user understands why, for example after the first order. Do not ask at the first start. Somebody who says no does not see the question again.
- The app must work without notifications.
- No private text in the message. It is visible on a locked phone. Apple forbids sensitive personal information in it.
- Let users switch off advertising. Apple wants a clear yes from the user before you send any ([rule 4.5.4](https://developer.apple.com/app-store/review/guidelines/#apple-sites-and-services)).
- **A message from the app can be misused.** With the action **Trigger Push Notification**, FlutterFlow's rule checks only who sends, not to whom or what. Somebody who changes the app could write anything to your users. For anything important, send from a [Cloud Function](cloud-functions.md) that checks this. If you write your Firestore rules by hand, the action also fails until they allow it.
- Test on a real phone, with the app open, in the background and closed.
