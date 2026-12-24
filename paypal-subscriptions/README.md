# PayPal subscriptions that keep charging after WHMCS moved on

A PayPal subscription lives at PayPal, not in WHMCS. Cancel the service, change the price or move the client to a card, and PayPal can go on taking the old amount every month. WHMCS keeps the subscription number in the Subscription ID field of the service and [removes it when it cancels the subscription](https://docs.whmcs.com/9-0/payments/payment-gateway-modules/paypal-basic/), so the IDs left behind show where to look. These read-only queries list them.

| Query | What a row means |
|---|---|
| [1-closed-but-subscription-stored.sql](1-closed-but-subscription-stored.sql) | The service, add-on or domain is closed and its subscription ID is still there: WHMCS did not cancel it. Covers every gateway that stores an ID, not only PayPal. |
| [2-open-but-moved-to-another-gateway.sql](2-open-but-moved-to-another-gateway.sql) | Still open, paid by card or bank transfer now, with the old PayPal ID on it. If PayPal still has it active, the client pays twice. |
| [3-paypal-payment-with-no-invoice.sql](3-paypal-payment-with-no-invoice.sql) | PayPal money that belongs to no invoice. With `open_items` = 0 the client has nothing left with you. |
| [4-subscription-pays-less-than-the-invoice.sql](4-subscription-pays-less-than-the-invoice.sql) | PayPal paid the old amount and the invoice stays open for the difference. Usual after a price increase. |
| [5-overdue-although-subscribed.sql](5-overdue-although-subscribed.sql) | The service has a subscription, the invoice is more than 3 days late and nothing came in. The subscription probably ended at PayPal. |

## Before you act

- WHMCS cannot tell you whether a subscription is still active. Look the ID up in your PayPal account first. A row here is a lead.
- Query 1, look at `open_items_on_it`. One subscription can [pay for a product, its add-ons and a domain together](https://docs.whmcs.com/9-0/payments/payment-gateway-modules/paypal-basic/). Above 0, cancelling it also stops the payments for what is still open: agree a new payment method with the client first.
- Queries 1 and 2, when PayPal shows it active: cancel it at PayPal, then clear the Subscription ID field on the service. When PayPal shows it cancelled, only clear the field.
- Query 3: find the subscription behind the payment at PayPal and cancel it, then refund the client or leave the money as credit, whichever they prefer. If the subscription belongs to a service that is still open, [add its ID to that service](https://docs.whmcs.com/9-0/troubleshooting/troubleshoot-payments/paypal/paypal-log-entries/) instead, or the same thing happens on the next payment.
- Query 4: collect the difference, and have the client start a new subscription at the current price.
- Query 5: ask the client to pay this invoice, and clear the ID once PayPal confirms the subscription is over.

## Stop it from happening again

Turn on [Automatic Subscription Management](https://docs.whmcs.com/9-1/system/general-settings/general-settings-invoices/) under Configuration > System Settings > General Settings > Invoices. WHMCS then tries to cancel the subscription on a cancellation request, on an order set to cancelled or fraud, and on an upgrade order. It covers PayPal Basic and 2CheckOut, and only PayPal profiles that start with `I`: the ones that start with `S` have to be cancelled at PayPal by hand. It was off on both of our own installs.

## What it found on our own installs

Neither install takes PayPal today. On one, query 2 found an active service paid by card with a PayPal ID still on it. Query 1 first listed a domain whose ID field held a nameserver, which is why values with a dot are skipped. Queries 3, 4 and 5 found nothing, so they have only been seen working on the synthetic data.

## Test

`../test.sh paypal-subscriptions` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as an ID WHMCS already cleared, a Stripe subscription, a refunded payment and an invoice exactly 3 days late) and compares each query with `test/expected-N`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- PayPal payments WHMCS refused or never recorded: [payment-not-recorded](../payment-not-recorded/)
- Clients still on PayPal Basic or Checkout, and records left on a removed gateway: [old-payment-gateway](../old-payment-gateway/)
- The same payment booked twice, or more than the invoice total: [duplicate-payments](../duplicate-payments/)
- Clients who asked to cancel and are still billed: [cancellation-requests](../cancellation-requests/)
- Card clients WHMCS cannot charge: [card-not-charged](../card-not-charged/)
- Guide: [Find duplicate payments in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-duplicate-payments/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these five queries.
