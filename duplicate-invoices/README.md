# Duplicate invoices in WHMCS

A client opens two invoices for the same month. Most of the time one of four things happened: the daily tasks ran twice, a failed run left a blank invoice behind, a service or add-on date was moved while its invoice was still open, or a registrar sync moved a domain date after the renewal invoice existed. These read-only queries find each cause.

Two different services for the same site, each with its own invoice, mean the client ordered twice: see [ordered-twice](../ordered-twice/). Two invoices with the same invoice number are a different problem: see [invoice-numbers](../invoice-numbers/). The plain case, the same period on two invoices, is [duplicate-payments/3-same-period-on-two-invoices.sql](../duplicate-payments/3-same-period-on-two-invoices.sql). Start there, then use this folder to find out why it happened.

| Query | What a row means |
|---|---|
| [1-daily-tasks-ran-twice.sql](1-daily-tasks-ran-twice.sql) | A day in the last 90 with more than one "Cron Job: Starting Daily Automation Tasks". Two crontab entries, or a control panel starting a second copy of `cron.php`. |
| [2-blank-invoices-still-open.sql](2-blank-invoices-still-open.sql) | An open invoice with no line items. When the daily tasks run twice at once, the second invoice is often empty, so the same-period query cannot see it. |
| [3-service-moved-with-invoice-open.sql](3-service-moved-with-invoice-open.sql) | An active or suspended service or add-on whose next due date no longer matches the period on its unpaid invoice. WHMCS bills each next due date once, so the cron bills the new date too. |
| [4-domain-date-changed-after-invoice.sql](4-domain-date-changed-after-invoice.sql) | An active domain whose next due date changed after the renewal invoice was created, usually by a registrar sync, while that invoice is unpaid. |

## Before you act

- Run on a copy of the database or with a read-only user.
- Cancel the invoice that is still open, after checking the client has not paid it. If the client paid both, the money arrived twice: see [duplicate-payments](../duplicate-payments/) before refunding or crediting anything.
- Keep a single crontab entry for `cron.php`. Every five minutes is fine, WHMCS performs the daily tasks once a day. Do not schedule it with `--force`. Cron stopped instead of running twice? See [cron-not-running](../cron-not-running/).
- Change a next due date only after the invoice for the current date is paid, or after you cancel that open invoice.
- After a registrar sync that moved many domain dates, run query 4 again.

## Limits

- Query 1 reads the activity log, and WHMCS trims it. On our installs the cron lines go back about four weeks, not 90 days, so an older double run may not show.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: a day the cron started twice, a blank open invoice, a service and an add-on moved with an invoice open, a domain renewed elsewhere, plus healthy cases) and compares each query with `test/expected-N.tsv`. Query 1 looks back from today, so its expected rows live in `test/expected-1.sql`.

## Full guide and the addon

- Step-by-step guide with the fixes: [Find duplicate invoices in WHMCS](https://www.designmastersolutions.com/whmcs-addons/whmcs-duplicate-invoices/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs the billing checks inside the WHMCS admin and shows how many records each one finds and the amount per currency. It never changes a record.
- The same period on two invoices and blank open invoices, flagged inside the WHMCS admin with a link to each invoice and an e-mail when a new one appears: [Brasa Billing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
