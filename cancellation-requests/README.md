# WHMCS cancellation requests that were never carried out

While a cancellation request is pending, [WHMCS does not generate invoices for that service](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-invoices/missing-service-invoices/). If nothing ends the service on the day it should end, it keeps running and nobody pays for it. The opposite also happens: the service is over, and the client is still billed for something that belonged to it. These read-only queries find both.

| Query | What a row means |
|---|---|
| [1-still-running-after-the-end-date.sql](1-still-running-after-the-end-date.sql) | The client asked to cancel, `should_have_ended` passed, and the service is still Active or Suspended. It uses server space and gets no invoice. |
| [2-still-asked-to-pay.sql](2-still-asked-to-pay.sql) | An open invoice for a period that starts on or after the day of the request. The client keeps getting reminders for a service they gave up. |
| [3-paid-after-asking-to-cancel.sql](3-paid-after-asking-to-cancel.sql) | The client paid for a new period after asking to cancel. Either a card was charged by mistake, or they changed their mind and the pending request will still end a paid service. |
| [4-addon-active-on-cancelled-service.sql](4-addon-active-on-cancelled-service.sql) | A paid add-on still Active although its service is Cancelled, Terminated or Fraud. The add-on has its own due date and price, so WHMCS can go on invoicing it. On one of our own installs this found an SSL add-on invoiced every year since its service was cancelled. |

When a service has more than one request, only the newest counts. Query 1 leaves out requests that came due since yesterday, because the daily cron may not have run yet, and End of Billing Period requests on services with no due date.

## Before you act

- Run on a copy of the database or with a read-only user.
- Query 1, first check the switch: Configuration > System Settings > Automation Settings > Cancellation Requests. When it is off, WHMCS waits for you to approve each request under Clients > Cancellation Requests. When it is on and a row still shows up, look in the Activity Log and the Module Log for a termination that failed on that service.
- Query 1, before you terminate anything: termination deletes the account on the server. A request can be months old, so confirm with the client that they no longer use the service.
- Query 2: cancel the invoice, or only that line when the invoice has other items. To have WHMCS do it from now on, turn on Cancellation Request Handling under Configuration > System Settings > General Settings > Invoices.
- Query 3: ask the client. If they want to stay, [void the request](https://docs.whmcs.com/9-1/products/cancellations/) with the X icon under Clients > Cancellation Requests. If they do not, refund the payment from the invoice.
- Query 4: check that the add-on is not in use somewhere else, then set it to Cancelled on the service page. Look at its past invoices before you decide on a refund.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as a request made today, a service that ends today, an older request replaced by a newer one, a period the client already used and a refunded invoice) and compares each query with `test/expected-N.sql`. The dates are relative to today, so the expected rows are SQL too.

## Related

- How many clients you lose each month, and what they paid: [mrr-and-churn](../mrr-and-churn/)
- SSL order still open after the service was cancelled: [ssl-not-issued](../ssl-not-issued/)
- Refunded in full and the service still runs: [refunded-still-active](../refunded-still-active/)
- PayPal still charging after the service was closed: [paypal-subscriptions](../paypal-subscriptions/)
- Overdue accounts never removed from the server: [not-terminated](../not-terminated/)
- Services WHMCS never invoices for other reasons: [unbilled-services](../unbilled-services/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these four queries.
