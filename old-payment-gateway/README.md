# WHMCS records left on an old payment gateway, and clients still on PayPal Basic or Checkout

You turned a payment gateway off and clients still get invoices they cannot pay with it. Or you use PayPal Basic or PayPal Checkout, which [PayPal stops supporting from 2027](https://docs.whmcs.com/9-1/payments/payment-gateway-modules/paypal-payments/): after that, WHMCS says their transactions will fail. These read-only queries list who and what is affected in both cases.

| Query | What a row means |
|---|---|
| [1-open-invoice-on-a-removed-gateway.sql](1-open-invoice-on-a-removed-gateway.sql) | An unpaid invoice set to a gateway that is not active, or to none. |
| [2-renewal-on-a-removed-gateway.sql](2-renewal-on-a-removed-gateway.sql) | A service, add-on or domain that renews and is set to a gateway that is not active. Next due first. |
| [3-client-default-is-a-removed-gateway.sql](3-client-default-is-a-removed-gateway.sql) | The client's profile still names a gateway that is not active. |
| [4-saved-card-on-a-removed-gateway.sql](4-saved-card-on-a-removed-gateway.sql) | A saved card or bank account tied to a gateway that is not active. `other_saved` = 0 means the client has nothing else on file. |
| [5-clients-still-on-legacy-paypal.sql](5-clients-still-on-legacy-paypal.sql) | A client whose renewals or open invoices use PayPal Basic (`paypal`) or PayPal Checkout (`paypalcheckout`). |
| [6-legacy-paypal-not-ready-for-2027.sql](6-legacy-paypal-not-ready-for-2027.sql) | One of those two modules is active and either still offered on the order form, or PayPal Payments is off. |

## Fix a gateway you removed (queries 1 to 4)

- Deactivate asks for a replacement gateway and [moves services, invoices, transactions and pay methods to it](https://docs.whmcs.com/9-1/payments/payment-gateways/#deactivating-gateway-modules). Records can still stay behind: see [this forum report](https://whmcs.community/topic/319646-invoice-generated-with-removed-payment-gateway/) and our own numbers below.
- Only a few rows: open the invoice, service or client profile in the admin and pick a working payment method.
- Many rows: activate the old gateway again, then deactivate it and choose the replacement. Run the queries again afterwards. We have not tried this on a live install, so take a backup first.
- Query 4: a card saved through one gateway usually cannot be charged by another. Ask the client to add the card again before the next renewal.

## Leave PayPal Basic and PayPal Checkout (queries 5 and 6)

1. [Activate PayPal Payments](https://docs.whmcs.com/9-1/payments/payment-gateway-tutorials/configure-paypal-payments/).
2. **Keep the old modules active.** WHMCS moves an invoice when the client opens it, or when a payment arrives from a client who has a PayPal Payments method stored, and it only does so while both are enabled.
3. Untick Show on Order Form on the old modules. WHMCS does not do this for you.
4. Run query 5 every month. The clients left are the ones who have not opened an invoice since: write to them. Rows with `subscriptions` above 0 pay by themselves and may never open one, so start there.

When WHMCS moves a subscription, PayPal may e-mail the client that it was cancelled. Tell them first.

## Limits

- "Active" here means `tblpaymentgateways` still holds a name for the gateway. A gateway that is only hidden from the order form keeps working and is not listed.
- Module names are the ones WHMCS ships. A renamed copy of a PayPal module is not recognised.
- This applies to self-hosted WHMCS. WHMCS says its Cloud version does not support the PayPal Payments module yet.

## What it found on our own installs

- One of the two: 18 clients whose profile still names one of two gateways that are gone, 14 of them with something open, and one saved card on a removed gateway with nothing else on file. Every invoice those 18 clients have is on a working gateway, so nobody was stopped from paying.
- The other: nothing.
- Queries 1, 2, 5 and 6 found nothing on either (neither install takes PayPal), so they have only been seen finding rows on the synthetic data. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh old-payment-gateway` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as a hidden gateway that still works, a paid invoice and a domain set to Do Not Renew) and compares each query with `test/expected-N`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- The other modules WHMCS removed, before updating to 9.1: [before-upgrading-to-9](../before-upgrading-to-9/)
- PayPal subscriptions that outlived the service: [paypal-subscriptions](../paypal-subscriptions/)
- Card clients WHMCS cannot charge: [card-not-charged](../card-not-charged/)
- Old open invoices nobody will pay: [unpaid-never-paid](../unpaid-never-paid/)
- Guide: [Find duplicate payments in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-duplicate-payments/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these six queries.
