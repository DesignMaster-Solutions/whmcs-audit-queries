# WHMCS clients suspended after they paid

WHMCS suspends by the next due date on the service, not by the invoice. When a payment closes the invoice without moving that date, the daily cron suspends a client who paid. When the open invoice is gone, a suspended client has nothing to pay to get back online. These read-only queries find both, plus the overdue services the cron tried and failed to suspend.

| Query | What a row means |
|---|---|
| [1-suspended-overdue-but-paid-ahead.sql](1-suspended-overdue-but-paid-ahead.sql) | Suspended for non-payment, but the next due date is today or later. The service is paid up and still off: usually the date was fixed after the suspension and nobody clicked Unsuspend. |
| [2-paid-but-due-date-did-not-move.sql](2-paid-but-due-date-did-not-move.sql) | The suspension that is coming. The invoice for the current due date is Paid, yet the service still points at that date. Payments from the last two days are left out, so a cron that has not run yet does not show up. |
| [3-suspended-with-nothing-to-pay.sql](3-suspended-with-nothing-to-pay.sql) | Overdue and suspended, but no Unpaid, Payment Pending or Overdue invoice for the service, so the client area offers nothing to pay. Often the invoice was cancelled. |
| [4-overdue-but-suspend-failed.sql](4-overdue-but-suspend-failed.sql) | The opposite case: overdue and still Active because the server module refused the suspension in the last 60 days (`last_failure`). WHMCS writes this only to the Activity Log. |

A service suspended by hand for another reason (abuse, for example), free accounts and one-time products are left out on purpose.

## Before you act

- Run on a copy of the database or with a read-only user.
- Queries 1 and 2: open the service under the client, set the next due date to the end of the period that was paid and save. Then click Unsuspend under Module Commands. In the other order, the next cron run suspends it again.
- Why it happens: WHMCS moves the due date only when the payment runs its own paid-invoice step. An invoice flipped to Paid another way (by hand, by the UpdateInvoice API or by a gateway module that closes it after removing a late fee) stays Paid while the service keeps the old date.
- Query 3: if the period was already paid, move the next due date and unsuspend. If it was not, set the cancelled invoice back to Unpaid on the invoice page so the client can pay it; the payment moves the due date.
- Query 4: search the Activity Log for `Module Suspend Failed - Service ID: <id>`. The text after it says why (missing username, removed server, module refusing the call). Fix that on the service, then click Suspend under Module Commands or let the next cron run do it.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: one service per case, plus the ones that must not match: a suspension for abuse, a payment from yesterday, a free account, a one-time product, a service that still has an Unpaid invoice, a log line for service 120 next to service 12, a failure 90 days old) and compares each query with `test/expected-N.sql`. The dates are relative to today, so the expected rows are SQL too.

## Full guide and the addon

- The payment never reached the invoice: [payment-not-recorded](../payment-not-recorded/)
- The opposite, a client who did not pay and was never suspended: [overdue-not-suspended](../overdue-not-suspended/)
- The client paid and only the late fee is left open: [late-fees](../late-fees/)
- Paid for a new order that never went live: [paid-but-pending](../paid-but-pending/)
- Step-by-step guide: [Find the clients WHMCS suspended after they paid](https://www.designmastersolutions.com/whmcs-addons/find-paid-but-suspended/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs the billing checks inside the WHMCS admin and shows how many records each one finds and the amount per currency. It never changes a record.
- The four queries as checks inside the WHMCS admin, with a link to each service and an e-mail when a new one appears: [Brasa Billing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
