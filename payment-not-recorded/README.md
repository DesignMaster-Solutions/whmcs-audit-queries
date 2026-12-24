# WHMCS payment not recorded: the client paid and the invoice is still unpaid

The client sends a receipt. The money is in your PayPal, Stripe or bank account. WHMCS still says Unpaid, keeps sending reminders and may suspend the service. These read-only queries show where the payment got lost: refused by WHMCS, seen and never booked, booked for less, or booked on nothing.

| Query | What a row means |
|---|---|
| [1-notifications-whmcs-refused.sql](1-notifications-whmcs-refused.sql) | The gateway called WHMCS and WHMCS refused the message: bad signature or hash, unknown invoice, module not active. One line per gateway and error, last 90 days. |
| [2-gateway-said-paid-invoice-open.sql](2-gateway-said-paid-invoice-open.sql) | The gateway log has a success for this invoice, and no payment is booked on it. |
| [3-charge-completed-never-booked.sql](3-charge-completed-never-booked.sql) | WHMCS recorded the charge as completed, and no transaction has that ID. `invoice_status` = `deleted` means the invoice is gone too. |
| [4-stuck-in-payment-pending.sql](4-stuck-in-payment-pending.sql) | Waiting for the bank for more than 10 days. |
| [5-gateway-went-quiet.sql](5-gateway-went-quiet.sql) | A gateway that used to bring payments brought none for 30 days, and clients on it are overdue. |
| [6-part-of-the-money-arrived.sql](6-part-of-the-money-arrived.sql) | A payment is there, but smaller than the total. `still_open` is what keeps the invoice unpaid. |
| [7-payment-not-linked-to-the-invoice.sql](7-payment-not-linked-to-the-invoice.sql) | The payment is on the client's account with no invoice, and an open invoice has the same amount. |

One client complaining: search the transaction ID in **Billing > Gateway Log** first. Several clients at once: start with queries 1 and 5.

## Why it happens

| What you see in the gateway log | Usual cause |
|---|---|
| Nothing at all | The gateway could not reach WHMCS. [WHMCS suggests](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-payments/unrecorded-transactions/) checking the callback URL at the gateway, then the firewall and ModSecurity. If you moved WHMCS to another address, [update the PayPal webhook URL](https://docs.whmcs.com/9-1/payments/payment-gateway-tutorials/update-the-paypal-webhook-url/). |
| `Signature Verification Failed` (PayPal) | Usually a subscription created before someone clicked **Unlink PayPal Account**. [WHMCS cannot record those payments](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-payments/paypal/missing-paypal-payments/) any more. |
| `MD5 Hash Failure`, `Hash Verification Failure` | [The secret word or key](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-payments/md5-hash-failures/) in WHMCS is not the one at the gateway. |
| `Gateway Module ... Not Activated` | You turned the module off and [the gateway still sends notifications](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-payments/gateway-module-activation-errors/). |
| `Transaction ID ... already exists` | Harmless. The gateway told WHMCS twice and the second one was ignored. |

## What to do with a row

1. **Find the payment at the gateway or in the bank statement.** Without it, stop here.
2. **Check that nobody booked it already** under another ID or on another invoice.
3. **Add it on the open invoice** with Add Payment: real date, amount, fee and the gateway's transaction ID. With the real ID, a late notification for the same payment is refused instead of booked twice. Do not use Mark Paid: on WHMCS 9 it closes the invoice with a credit note and [the income is missing from your reports](../paid-without-payment/).
4. **Fix the cause.** Fixing it only helps the next payments. The ones already lost have to be added by hand.
5. **Query 6:** check the gateway fee setting and the currency before you ask the client for the difference.
6. **Query 7:** link it to the invoice instead of adding a second payment.

If the service was suspended meanwhile, see [paid-but-suspended](../paid-but-suspended/).

## Seen on our own installs

We ran the seven queries on two live installs on WHMCS 9.1. Queries 2 to 7 came back empty on both, so those rows were only seen on synthetic data. Query 1 found three lines:

- `Invalid Response`, 7 times, on one install: `Gateway Module "stripe" Not Activated`. A Stripe account was still calling a module that is off.
- `Invalid Access Attempt`, 3 times, and `IPN Handshake Invalid`, once, on the other. The Stripe entries had an empty payload and no signature, and two of them came within minutes of the PayPal one. That looks like someone opening the callback URL, not like a lost payment.

So a line in query 1 is a reason to look, not a missing payment.

## Limits

- No query can see a notification that never arrived. Query 5 is the closest: it notices the silence. A gateway with fewer than 5 payments in those 90 days is not listed.
- Each module writes its own words in the log. Query 1 looks for invalid, hash, signature, not found, not activated and unrecognised. A module that only writes `Error` is not listed.
- Query 2 needs the invoice ID in the log entry under a name with invoice, order, custom or reference. A module that logs a success for something else about the invoice, such as an e-mail sent, shows up too.
- Query 3 only works for modules that fill the transaction history, such as the Stripe ones.
- Query 4 uses the last time the invoice changed. Any edit restarts the count.
- Someone may have emptied the gateway log at Utilities > System Cleanup. Queries 1 and 2 only see what is left.

## Test

`../test.sh payment-not-recorded` loads [test/fixture.sql](test/fixture.sql) (synthetic: errors on the last day of the window and one day before it, log entries that name another invoice, partial refunds, late fees, a gateway one payment short of the limit) and compares each query with its expected rows. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- The payments already cover the invoice and it is still open: [paid-without-payment](../paid-without-payment/), query 6
- PayPal payments with no invoice: [paypal-subscriptions](../paypal-subscriptions/)
- The same payment booked twice: [duplicate-payments](../duplicate-payments/)
- WHMCS never tried to charge the card: [card-not-charged](../card-not-charged/)
- Guide: [How to find duplicate payments in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-duplicate-payments/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. With a link to each record and an e-mail when a new one appears: [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace).
