# Payments: RevenueCat and Stripe

**Nothing on this page was paid or sold.** The settings passed dry runs with made-up keys and SDK 0.0.41+1 (2026-12-24), and nothing was pushed. The rest comes from the linked pages. Use this page to choose and to prepare. Let somebody with experience look at it before real money moves.

## Which one?

| You sell | Use | Why |
|---|---|---|
| Something digital inside the app: premium, subscription, coins, a course | The payment system of the store. *RevenueCat* makes that easier | Apple and Google generally want it ([Apple 3.1.1](https://developer.apple.com/app-store/review/guidelines/#in-app-purchase), [Google](https://support.google.com/googleplay/android-developer/answer/9858738)) |
| Real things, or a service outside the app: clothes, a haircut, a ride | *Stripe*, or a similar service | The stores do not allow their own system for this |

There are exceptions, and they differ between countries. In the United States, for example, both stores now allow more ways ([Apple](https://developer.apple.com/app-store/review/guidelines/#in-app-purchase), [Google](https://support.google.com/googleplay/android-developer/answer/15582165)). This changes often. Read the linked rules for your case on the day you build.

## Rules for an agent

- **Test mode only.** Switching to real payments is a decision of the user, in their own accounts.
- Never ask for a key in the chat, and never write one into a script. The user types it into FlutterFlow.
- A key that starts with `sk_` or `rk_` is secret. It may never be in the app. A key that starts with `pk_` may be ([docs](https://docs.stripe.com/keys)).
- Do not make products, change prices, give refunds or accept contracts.

## Subscriptions with RevenueCat

What the user sets up first ([FlutterFlow docs](https://docs.flutterflow.io/integrations/payments/revenuecat)):

1. The paid developer account of each store, with the agreements for paid apps accepted.
2. The subscription in App Store Connect and in the Play Console.
3. A project in RevenueCat with the same product names, an *entitlement* such as `pro`, and an *offering*. An entitlement is what the buyer gets. An offering is what you show for sale.
4. The public SDK keys in FlutterFlow, under **Settings & Integrations > In App Purchases & Subscriptions > RevenueCat**.

The Play Console may say `Your app doesn't have any in-app products yet`. It wants to see a build with payments in it first. FlutterFlow's page above shows the way round: switch RevenueCat on with any text as the key, and upload that build to closed testing. Put the real key in before the release.

Then a page. The two buttons use actions that the SDK calls *internal*: they can change without notice. You can also add them in the editor.

```dart
// at the top of the file, with the other imports
import 'package:flutterflow_ai/src/internal_sdk.dart' as internal;
```

```dart
final hasPro = app.customFunction(
  'hasPro',
  args: {'entitlements': listOf(string)},
  returns: bool_,
  description: 'Says whether the person has the entitlement pro.',
  code: "return entitlements?.contains('pro') ?? false;",
);

app.ensurePage(
  'ProPage',
  route: '/pro',
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      children: [
        Text(
          'You have Pro',
          visible: CustomFunction(
            hasPro,
            args: {'entitlements': RevenueCat(RevenueCatField.entitlementIds)},
          ),
        ),
        Button(
          'Go Pro',
          name: 'GoProButton',
          width: double.infinity,
          height: 48,
          visible: Not(CustomFunction(
              hasPro,
              args: {'entitlements': RevenueCat(RevenueCatField.entitlementIds)},
            )),
          onTap: [
            ProtoAction(
              internal.Actions.revenueCatShowPaywall(
                requiredEntitlementId: 'pro',
              ),
            ),
          ],
        ),
        Button(
          'Restore purchases',
          name: 'RestoreButton',
          variant: ButtonVariant.outlined,
          textColor: Colors.primaryText,
          width: double.infinity,
          height: 48,
          onTap: [ProtoAction(internal.Actions.revenueCatRestore())],
        ),
      ],
    ),
  ),
);
```

- `hasPro` looks for the entitlement `pro`. The ready value `hasActiveSubscription` is true for any subscription, and we expect it to miss somebody who paid once for ever.
- **Restore purchases is needed.** Somebody with a new phone has already paid. Apple asks for it.
- Show the price and the length of the subscription before the purchase, and links to your terms and privacy page. The price comes from the store. Do not type it into a text.
- Hiding a page is not protection. If the paid content is on a server, the server must check the subscription too.
- **A tester on Google Play can pay real money.** Being in a test group is not enough. First add the Google account of each tester as a *license tester* in the Play Console ([docs](https://developer.android.com/google/play/billing/test)). On an iPhone use a Sandbox account or TestFlight. Buy only when the payment window says that it is a test.
- Test on a real phone: buy, cancel, restore, no internet. A simulator often shows no products.
- Test two accounts on one phone: buy with the first, sign out, sign in with the second, restore. By default RevenueCat then moves the purchase to the second account ([docs](https://www.revenuecat.com/docs/projects/restore-behavior)).
- Deleting the account does not stop the subscription. Tell people to cancel it in the store first, or they keep paying.

## Payments with Stripe

What it needs: sign-in with Firebase, the config files of Firebase, and the **Blaze** plan, because FlutterFlow puts the payment service into a Cloud Function ([docs](https://docs.flutterflow.io/integrations/payments/stripe)). Without sign-in and the config files, the dry run stops with `Stripe payments use cloud functions which require Firebase Auth to be enabled`.

1. The user makes a Stripe account and stays in **test mode**.
2. The user types the two test keys into FlutterFlow, under **Settings & Integrations > In App Purchases & Subscriptions > Stripe**, in the part for test keys, with the name and the country of the shop.
3. The user presses **Deploy**.

   The secret key belongs only in the field for the secret key. After that, treat the exported folder `generated_code/firebase/functions/` as private: do not open it in a chat, share it or put it into git. See [API keys](state-actions-and-data.md#api-keys).
4. In the editor, add the action **Stripe Payment** to a button. The amount is in the smallest unit: `$24.99` is `2499`. Some currencies have no smaller unit: 1925 yen is `1925`. Look in the Stripe test dashboard whether the amount is right.
5. Pay with a [test card](https://docs.stripe.com/testing), never with a real one. Try also a card that is refused, and one that asks for an extra check.

**The app sends the amount.** Somebody can change an app on their own phone. Before you send goods, compare what was paid with the real price, on a server or in the Stripe dashboard. The same is true for "payment worked": trust Stripe, not a message from the app. See [a webhook needs its own check](cloud-functions.md#a-webhook-needs-its-own-check).

## Before real money

- [ ] The rules of the stores allow this way of paying for this product
- [ ] Terms, privacy page, contact address and a rule for refunds
- [ ] Taxes: ask an accountant in your country
- [ ] Every test above passed on a real phone
- [ ] A second person looked at the payment part
- [ ] The user, not an agent, switches from test to real
