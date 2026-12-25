# Old unpaid invoices in WHMCS that nobody will pay

Old Unpaid invoices make the outstanding total look healthier than it is, keep overdue e-mails going to people who left and hide the overdue invoices that still matter. These read-only queries list the ones to look at first.

| Query | What a row means |
|---|---|
| [1-open-invoices-of-closed-clients.sql](1-open-invoices-of-closed-clients.sql) | The client is Closed but the invoice is still Unpaid or Payment Pending. Close Clients Account cancels Unpaid invoices, so the account was closed some other way or the invoice came later. |
| [2-unpaid-for-more-than-a-year.sql](2-unpaid-for-more-than-a-year.sql) | More than 365 days past due. Look at `credit` and `paid`: Enable Auto Cancellation never cancels an invoice with a partial payment or applied credit, however old it is. |
| [3-inactive-clients-90-days-overdue.sql](3-inactive-clients-90-days-overdue.sql) | The client is Inactive and the invoice is more than 90 days past due. `overdue_notices_off` = 0 means the overdue notices are still on for that client. |
| [4-due-before-it-was-created.sql](4-due-before-it-was-created.sql) | The due date is earlier than the invoice date, so the invoice was born overdue. Reminders, late fees and suspension can fire on day one. |

The same invoice can show up in more than one query.

## Before you act

- Run on a copy of the database or with a read-only user.
- Cancel only what you will not collect. Cancelling an invoice stops payment on it and does not touch the related services. On WHMCS 9.1 it also creates a credit note. Check with your accountant before writing off a real debt.
- If `credit` or `paid` is above zero, decide what happens to that money before you cancel.
- Already cancelled some that had a payment? Query 5 in [../paid-without-payment](../paid-without-payment/) lists them.
- To let WHMCS do it from now on: Configuration > System Settings > Automation Settings, Billing Settings, turn on Enable Auto Cancellation and set Days Overdue. It still skips the part-paid ones, so run query 2 now and then.
- The client left but the debt stands? Turn off Overdue Notices on the client's Profile tab.
- For query 4, correct the due date on the invoice if the client still owes it.
- The invoice only lists other invoices ("Invoice #101")? It is a Mass Payment leftover: see [../mass-payment](../mass-payment/) before you count it as debt.
- The client pays by card and still wants the service? See why it was not charged in [../card-not-charged](../card-not-charged/) before you cancel.

Before you give up on a client, check that the invoice was ever sent: [../emails-not-sent](../emails-not-sent/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: closed, inactive and active clients, part-paid and credited invoices, invoices exactly 90 and 365 days late, plus paid and cancelled ones) and compares each query with `test/expected-N.sql`. The dates are relative to today, so the expected rows are SQL too.

## Full guide and the addon

- What clients owed you on a past day, such as December 31: [year-end-accounting](../year-end-accounting/)
- The client owes and the service is still online: [overdue-not-suspended](../overdue-not-suspended/)
- Step-by-step guide: [Find the unpaid WHMCS invoices nobody will ever pay](https://www.designmastersolutions.com/whmcs-addons/unpaid-invoices-never-paid/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs the billing checks inside the WHMCS admin and shows how many records each one finds and the amount per currency. It never changes a record.
- Queries 1, 2 and 4 as checks inside the WHMCS admin (the Inactive client list is only here), with a link to each invoice and an e-mail when a new one appears: [Brasa Billing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
