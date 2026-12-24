# WHMCS skipped an invoice: find the periods nobody billed

The client paid until March, the next due date says August, and there is no invoice for the months in between. Nothing looks late, so nobody notices. These read-only queries find services, add-ons and domains whose date moved past a period without a paid invoice.

| Query | What a row means |
|---|---|
| [1-service-date-jumped.sql](1-service-date-jumped.sql) | The next due date of the service is more than one cycle after the last period paid. `periods_skipped` and `amount_not_billed` say how much is missing. |
| [2-gap-in-the-middle.sql](2-gap-in-the-middle.sql) | Billing went back to normal, but there is a hole in the last two years: a period with no invoice between two that have one. |
| [3-addon-date-jumped.sql](3-addon-date-jumped.sql) | Same as query 1, for add-ons. |
| [4-domain-date-jumped.sql](4-domain-date-jumped.sql) | Same as query 1, for domains. A renewal paid for several years at once is left out. |
| [5-invoice-marked-paid-twice.sql](5-invoice-marked-paid-twice.sql) | WHMCS marked the same renewal invoice as Paid more than once. This is a usual cause of a skipped period. |
| [6-next-period-will-not-be-billed.sql](6-next-period-will-not-be-billed.sql) | Not lost yet: the item is due today or later, and the invoice for that date was cancelled or deleted. |
| [7-never-paid-and-not-overdue.sql](7-never-paid-and-not-overdue.sql) | The service is older than one cycle, has no paid invoice, and is not overdue. |

Start with query 6. Those are the rows you can still fix in time.

## Why WHMCS skips a period

- **An invoice was marked Paid twice.** Each time, WHMCS moves the next due date one cycle ahead. A refund followed by a new charge on the same invoice does this. WHMCS describes it in [Unexpected Next Due Date](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-invoices/unexpected-next-due-date/).
- **The invoice was cancelled or deleted.** WHMCS [does not create a second invoice](https://docs.whmcs.com/9-1/billing-and-invoicing/billing-logic/) for the same item and the same due date, even if the first one is gone.
- **Someone typed a new date** on the service, or an import, a script or a registrar sync did.

More causes for a missing invoice: [Missing Service Invoices](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-invoices/missing-service-invoices/).

## What to do with a row

First check that the client did not pay some other way. `paid_custom_lines` above 0 means there is a paid invoice line, typed by hand, that names the domain. Open it before you charge anyone.

- **Queries 1, 3 and 4:** read `skipped_invoices`. Empty means no invoice exists for those periods. `Cancelled` or `Refunded` may have been your decision. `Unpaid` means the invoice is still there to collect.
- **To bill a missing period:** create an invoice by hand for it. Moving the next due date back also works when no invoice ever existed for that date, but the service becomes overdue at once and the cron may suspend it.
- **Query 2:** create the invoice by hand. Leave the next due date alone, it is right.
- **Query 5:** compare `times_marked_paid` with `payments`, then open each item in `renews` and check its next due date.
- **Query 6:** if the client should pay, create the invoice by hand before the due date. If you cancelled it on purpose, there is nothing to do.
- **Query 7:** a free first period or a deal is fine. Otherwise, bill it.

Before you charge for an old period, decide if it is worth it. A client who gets a bill for last year will ask why.

## Seen on our own installs

Two live installs on WHMCS 9.1:

- Query 2 found 9 services with a hole. Most were a full year of hosting with no invoice and no credit to explain it.
- One hole was a quarter that started right after an invoice was refunded, charged again and marked Paid twice. Query 5 lists that invoice.
- Query 1 found two services. One was a real two-year jump. The other had been paid on a line typed by hand, which is why `paid_custom_lines` exists.
- Query 4 found 17 domains on one install. Many are in a registry where the owner can renew directly, and the sync moves the date. Treat that list as a clue, not as lost money.
- Query 7 found two services with an agreed later start. Queries 3 and 6 found nothing, so their rows were only seen on synthetic data.

## Limits

- `amount_not_billed` uses today's recurring price. Query 2 uses the price of the invoice before the hole. Both are in the client's currency, without tax.
- The queries compare the due date on invoice lines. If someone edited those lines, the result changes.
- Services and add-ons upgraded after the last paid period are left out of queries 1 and 3, and so are services on a prorated first invoice.
- A change of billing cycle can look like a jump in queries 1 and 3. Check it before you charge.
- Query 2 needs MySQL 8 or MariaDB 10.2 or newer. It looks at services only.
- Query 5 needs the English text WHMCS writes to the Activity Log, and only sees what is still in the log.

## Test

`../test.sh skipped-billing-periods` loads [test/fixture.sql](test/fixture.sql) (synthetic: every billing cycle, dates one day inside and outside each limit, several years paid at once, upgrades, prorated invoices, cancelled, deleted and refunded invoices) and compares each query with its expected rows. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Active items WHMCS is not invoicing at all: [unbilled-services](../unbilled-services/)
- One payment booked twice: [duplicate-payments](../duplicate-payments/)
- An unpaid invoice hidden by a due date that is ahead: [overdue-not-suspended](../overdue-not-suspended/)
- Domains paid for and not renewed: [domain-not-renewed](../domain-not-renewed/)
- Guide: [Find the services WHMCS never invoices](https://www.designmastersolutions.com/whmcs-addons/find-unbilled-services/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists each record with a link. Neither looks for skipped periods, so keep these queries.
