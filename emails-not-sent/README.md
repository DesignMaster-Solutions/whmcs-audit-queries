# WHMCS not sending invoice e-mails

"I never got the invoice." The client may be right: the e-mail can be switched off for everybody, turned off in that client's profile, stopped by a hook, or never sent because the invoice was created by hand. These read-only queries tell the cases apart, and list the open invoices nobody was told about.

| Query | What a row means |
|---|---|
| [1-email-switched-off.sql](1-email-switched-off.sql) | A setting or a disabled template that stops invoice e-mails for every client. |
| [2-client-opted-out.sql](2-client-opted-out.sql) | A client with an open invoice whose profile has invoice e-mails off, with no contact receiving them, or overdue notices off. |
| [3-open-invoice-never-emailed.sql](3-open-invoice-never-emailed.sql) | An open invoice no logged e-mail mentions. `other_emails_since` above 0 = the client gets your other e-mails. |
| [4-overdue-without-a-notice.sql](4-overdue-without-a-notice.sql) | An overdue invoice past your first notice day, with no e-mail about it since the due date. |
| [5-send-errors.sql](5-send-errors.sql) | An error WHMCS wrote while sending: aborted by a hook, no recipients, SMTP refused. How many times and when it last happened. |
| [6-mass-mail-not-delivered.sql](6-mass-mail-not-delivered.sql) | A mass mail WHMCS gave up on, or that has waited in the queue for over a day. |

Start with 1 and 5: one row there can explain every row in 3 and 4.

No rows at all, and the client still got nothing? If the e-mail is in the log and the activity log has no error, WHMCS says [the problem is delivery, not sending](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-email/unsent-general-emails/). Look at the spam folder, SPF and DKIM, and check the address with [client-email-typos](../client-email-typos/).

## What to do with each result

- **Query 1**: `where_to_fix` is the page in the admin. A reminder set to 0 is not sent, and that can be on purpose. Disable Email Sending is meant for test installs, so check it first after a migration.
- **Query 2**: the client may have asked for it. If not, tick Invoice Emails and Overdue Notices on the client's Profile tab, or Invoice Emails on one contact.
- **Query 3**: open the invoice and send Invoice Created from there. An invoice made in the admin is only e-mailed if you choose to, so a row can be one you left for later.
- **Query 4**: many rows with nothing in query 1 or 5 means the daily run is not reaching the reminders: see [cron-not-running](../cron-not-running/). One or two rows can be invoices whose due date you moved.
- **Query 5**: WHMCS has a page for each message: [aborted by hook](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-email/sending-aborted-by-hook/), [aborted by configuration](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-email/sending-aborted-configuration/), [no recipients](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-email/no-recipients-errors/), [recipients failed](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-email/failed-recipients/), [message body empty](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-email/message-body-empty-errors/), [SMTP connection](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-email/smtp/smtp-connection-errors/).
- **Query 6**: check whether the message still matters before you send it again.

## How an e-mail is matched to an invoice

The WHMCS e-mail log has no invoice column. Queries 3 and 4 look for the invoice ID, as a whole number, or the invoice number in the subject and body of e-mails to that client. Looking for the `viewinvoice.php` link is not enough: our Brazilian install uses its own templates and none of its current invoice e-mails has that link.

We tried it on the 451 invoices our two installs created since June 2026: 443 had an e-mail that mentions them. Looking for a wrong number on purpose matched 1.

## Seen on our own installs

Two live installs, both on WHMCS 9.1:

- Query 3 found 2 of 6 open invoices on one: monthly invoices created ahead by hand and not sent yet. The other had none in 36.
- Query 5 found the hook we use to silence e-mails during our own purchase tests, on both.
- Query 6 found 870 rows on one, from five holiday notices between 2022 and 2024. WHMCS retried and gave up. No reason was recorded.
- Queries 1, 2 and 4 found nothing on either, so their rows were only seen on synthetic data. So were the error messages of query 5 other than the hook: they come from the WHMCS documentation.

## Limits

- An invoice e-mail in the log means WHMCS handed it over, not that it arrived.
- An ID that also appears as another number in the same client's e-mails hides that invoice. Short IDs, such as 12, are the most likely.
- A template that does not print the invoice ID or number makes every invoice look unsent. If query 3 lists nearly all your open invoices, check that first.
- Invoices older than the first e-mail in the log are left out, because there is nothing to compare with.
- Query 1 does not see a template that was deleted. WHMCS lists that as [a cause of missing reminders](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-invoices/missing-payment-reminders/).
- Queries 2 and 6 need WHMCS 8 or newer.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: each case above, plus cases that must not match, such as an e-mail that names invoice 3021 when the open one is 302, a contact who receives the invoices, and a ticket whose subject quotes an SMTP error) and compares each query with its expected rows. Then it applies [test/healthy.sql](test/healthy.sql) and every query must return nothing.

## Related

- The other direction, client e-mails that never become a ticket: [tickets-not-imported](../tickets-not-imported/)
- The address itself is wrong: [client-email-typos](../client-email-typos/)
- Nothing runs, not only the e-mails: [cron-not-running](../cron-not-running/)
- Old open invoices nobody will pay: [unpaid-never-paid](../unpaid-never-paid/)
- Guide: [Find the clients your invoices never reach](https://www.designmastersolutions.com/whmcs-addons/whmcs-client-email-typos/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Our addons do not check e-mail settings. [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free) counts the billing problems behind an unpaid invoice, and [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists each one.
