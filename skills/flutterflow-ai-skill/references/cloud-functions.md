# Cloud Functions

A Cloud Function is a piece of code that runs on a server, not in the app. FlutterFlow can make two kinds: **Firebase Cloud Functions** (JavaScript) and **Supabase Edge Functions** (TypeScript).

How this page was checked (2026-12-24): we ran the example function on our own computer with test data. We did not deploy any function, because Firebase asks for a plan that can cost money. The setup steps and the prices come from the official docs linked below.

## Do you need one?

| You want to | Function? |
|---|---|
| Use a private API key, such as for an AI or payment service | Yes. Everything inside the app can be read by others. |
| Change something that users must not be able to change themselves: a role, a balance, "has paid" | Yes |
| Take a message from another service (a *webhook*), such as "payment done" | Yes |
| Do something at a fixed time, or when data changes and the app is closed | Yes |
| Read or save the user's own data | No. Use the database and its rules. |
| Count, sort or format a short list | No. Use a custom function in the app. |

## Money first

Tell the user this before you start, and wait for a yes:

- Firebase deploys functions only on the **Blaze** plan. It has a free amount each month and needs a payment card. Above the free amount you pay for use ([docs](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans)).
- **A budget alert only sends an email. It does not stop anything.** Firebase now also has a **spend cap** for a few services, and Cloud Functions is one of them. At 100% the service is paused for the rest of the month. It does not cover the database or file storage ([docs](https://firebase.google.com/docs/projects/billing/avoid-surprise-bills)). We have not tested it.
- Supabase counts the calls of Edge Functions and has its own prices ([docs](https://supabase.com/docs/guides/functions/pricing)).
- An AI or payment service behind the function has its own bill.
- A function that changes the same data that starts it can start itself again and again. This is a common way to get a large bill.

An agent does not switch on Blaze, enter a card or deploy a function. The user does that.

## Make one in FlutterFlow

1. Open **Cloud Functions** in the left menu, click **+** and choose Firebase or Supabase.
2. Set the name, the parameters and the return value.
3. Firebase: turn on **Require Authentication** if only signed-in users may call it. Set the **region** to the region of the Firebase project. Do not leave it at *default*.
   Supabase: leave **Verify JWT** on, but do not count on it alone. A request with only the public key of the app passes this check too ([docs](https://supabase.com/docs/guides/functions/auth-headers)). The function itself must look who is signed in, and refuse when nobody is ([docs](https://supabase.com/docs/guides/functions/auth)). Turn on **Enable CORS** if the app also runs in a web browser.
4. Click **[</>]** for the starter code, copy it into the editor and write your part.
5. Save. The user clicks **Deploy**.
6. The function is now an action. Give the action an output name to use the answer.

Source: [FlutterFlow docs](https://docs.flutterflow.io/concepts/custom-code/cloud-functions). The SDK can also write a Supabase Edge Function from a script (`flutterflow ai docs integrations`). We have not tested that. It does not check the code of the function.

## A safe example

This Firebase function counts the finished or open books of the person who calls it:

```js
const functions = require('firebase-functions');
const admin = require('firebase-admin');
if (!admin.apps.length) {
  admin.initializeApp();
}

exports.countMyBooks = functions
  .region('us-central1')
  .runWith({ timeoutSeconds: 10, memory: '256MB', maxInstances: 5 })
  .https.onCall(async (data, context) => {
    // Who is asking? Take it from the sign-in, never from the app's data.
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'Sign in first.');
    }
    const status = data?.status;
    if (status !== 'finished' && status !== 'open') {
      throw new functions.https.HttpsError('invalid-argument', 'Unknown status.');
    }
    const result = await admin.firestore()
      .collection('books')
      .where('owner', '==', context.auth.uid)
      .where('finished', '==', status === 'finished')
      .count()
      .get();
    return { count: result.data().count };
  });
```

We ran it with `firebase-functions` 4 and a pretend database. Without a sign-in it answered `unauthenticated`. With a wrong status it answered `invalid-argument`. When the app also sent another user's ID, the function still counted only the caller's books.

The rules behind it:

1. **Take the user from `context.auth.uid`, never from the data.** In a Supabase function, take the user from the checked sign-in token. The app's data can be changed by anyone. For something only an admin may do, read the role of that user on the server, from a place that the user cannot write to. The user's own `users` document is not such a place. See [the rule for roles](sign-in-and-private-data.md#the-rule-that-protects-the-data).
2. **Server code skips your database rules.** So the function has to check for itself what this user may see.
3. **Check every value** before you use it.
4. **Answer with a clear error** (`HttpsError`), so the app can show a message. In the app, handle the failed answer too.
5. **Set limits:** `timeoutSeconds`, `memory` and `maxInstances`. The last one limits how many copies run at the same time, and with it the cost of a mistake.
6. **Wait for the work to finish** with `await` before you return.
7. The name after `exports.` must be exactly the name in FlutterFlow.

The example needs a `finished` field (true or false) in every document of `books`. The list in [sign-in and private data](sign-in-and-private-data.md) does not have it, so add it there first.

## A webhook needs its own check

A webhook comes from another service, so there is no signed-in user, and **Require Authentication** or **Verify JWT** may refuse it. If you turn those off, anyone on the internet can call the function. Without another check, a stranger can send a false "payment done".

- Check the *signature* that the service sends with each message, before you use anything in it. The service's docs show how, and which secret it needs. Keep that secret on the server. For Stripe, see [its page](https://docs.stripe.com/webhooks#verify-events).
- Refuse every message without a good signature.
- The same message can arrive twice. Save its ID, and do the work only once.

We have not tested a webhook.

## Secrets

Do not write a key into the code of a function. Firebase keeps it in Secret Manager. For a function like the example above, add `secrets: ['MY_KEY']` inside `runWith({ ... })` and read it with `process.env.MY_KEY`. Without the first part, the value is empty ([docs](https://firebase.google.com/docs/functions/1st-gen/config-env-1st)). We have not tested this. Supabase has **Edge Functions > Secrets**, and the code reads it with `Deno.env.get('NAME')`. The user types the value there. It does not go into the chat.

## When a deploy fails

- The project is not on Blaze, or the payment on Google's side has a problem.
- The project still uses the old access with the address `firebase@flutterflow.io`, which FlutterFlow is turning off. Do not give that address new rights. The person responsible for the Firebase project chooses **Reconnect Firebase Project** under **Settings & Integrations > Project Setup > Firebase** ([docs](https://docs.flutterflow.io/integrations/firebase/connect-to-firebase)).
- `package.json` asks for an old Node.js. Node.js 20 stopped on 2026-10-30. FlutterFlow uses 22 for new functions, and Google plans to switch 22 off on 2027-10-31 ([dates](https://cloud.google.com/functions/docs/runtime-support)).
- The name in the code and in FlutterFlow is different.
- A function was changed between a web request and a *callable* function (one that the app calls). Firebase refuses that. It has to be deleted and made again, so ask the user first.

A deploy is not part of FlutterFlow's undo. Save the working code before you replace it.

## After a deploy

Call it from the app signed in, signed out and with a wrong value. Then read the logs in the Firebase or Supabase console. Do not log keys, passwords or personal data.
