# WHMCS services, add-ons and domains that are never invoiced

A missing invoice makes no noise: the client is not chased, nothing shows as overdue and the service keeps running. These read-only queries list the active, recurring, priced items that WHMCS is not billing, and say why.

| Query | What a row means |
|---|---|
| [1-past-due-with-no-open-invoice.sql](1-past-due-with-no-open-invoice.sql) | The due date passed and there is no Unpaid or Payment Pending invoice for the item. Usually the invoice was deleted or cancelled: WHMCS does not create a second one for a due date it already invoiced. |
| [2-no-next-due-date.sql](2-no-next-due-date.sql) | The next due date is empty, left by an import, a manual edit or the API. The cron bills by that date, so the item is never invoiced. |
| [3-due-date-years-away.sql](3-due-date-years-away.sql) | A service or add-on due more than five years from now, such as 2062 typed for 2026. |
| [4-addon-whose-service-was-deleted.sql](4-addon-whose-service-was-deleted.sql) | An add-on still Active after its service was deleted. The admin lists add-ons under their service, so no page shows it. `client_deleted = 1` means the client is gone too. |

Queries 1 to 3 leave out free and one-time items, items priced at zero, and domains set to Do Not Renew. An overdue add-on from query 4 also appears in query 1: check query 4 first, because the fix is different.

## Before you act

- Run on a copy of the database or with a read-only user.
- Query 1: open the item and look at its invoices. If the last one is Paid, the problem is a date that did not move: see [paid-but-suspended](../paid-but-suspended/). If it was cancelled or deleted, set the next due date one day earlier, save, then click Generate Due Invoices on the client Summary tab.
- Query 1, if the service has a pending cancellation request: WHMCS does not invoice it at all. Moving the date changes nothing. See [cancellation-requests](../cancellation-requests/).
- Queries 2 and 3: set the correct next due date on the service, add-on or domain and save. The cron bills it from there.
- Query 4: there is no service page to open it from. Cancel it through the WHMCS API, `UpdateClientAddon` with the add-on `id` and status `Cancelled`.
- Whether to bill the client for the months that were missed is a decision for you and the client, not for the query.
- Many rows at once? Check under Utilities > Automation Status that the cron runs every day, or run [cron-not-running](../cron-not-running/).

One-off work and accepted quotes are not services, so they are not here: see [work-not-billed](../work-not-billed/).

Disk, bandwidth and accounts left on the server that nobody pays for: [../usage-not-billed](../usage-not-billed/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases, plus the ones that must not match: an open invoice, a Payment Pending one, a suspended service, a free account, one-time items, a service paid three years ahead, a ten-year domain, a domain set to Do Not Renew, an invoice for add-on 12 next to service 12) and compares each query with `test/expected-N`.

## Full guide and the addon

- The date moved ahead and left a period with no invoice: [skipped-billing-periods](../skipped-billing-periods/)
- Step-by-step guide: [Find the services WHMCS never invoices](https://www.designmastersolutions.com/whmcs-addons/find-unbilled-services/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs the billing checks inside the WHMCS admin and shows how many records each one finds and the amount per currency. It never changes a record.
- Inside the WHMCS admin, with a link to each record and an e-mail when a new one appears: [Brasa Billing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). It runs queries 1 to 3 as checks; from query 4 it reports the add-ons with a price that are already past due.
