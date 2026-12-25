# WHMCS not importing tickets from e-mail

A client says "I wrote to support three times" and there is no ticket. With e-mail piping or importing on, WHMCS reads the message, decides not to import it, and leaves one line in a log few people open. These read-only queries show what was refused, from whom, and which settings cause it.

| Query | What a row means |
|---|---|
| [1-refused-by-reason.sql](1-refused-by-reason.sql) | How many e-mails were refused for each reason in the last 90 days of the import log. Start here. |
| [2-client-refused.sql](2-client-refused.sql) | The refused ones that came from a client, a contact or a login user. Answer these first. |
| [3-reply-blocked-in-ticket.sql](3-reply-blocked-in-ticket.sql) | Replies held back from a ticket that exists. `answered_after` = 0 means nobody replied since. |
| [4-import-gone-quiet.sql](4-import-gone-quiet.sql) | The import worked, at least 30 e-mails in 30 days, then nothing for over a week. |
| [5-client-in-spam-control.sql](5-client-in-spam-control.sql) | A client's address sits in Spam Control, for example after a Block Sender click. |
| [6-departments-share-a-mailbox.sql](6-departments-share-a-mailbox.sql) | Two departments on one address or one mailbox. |
| [7-admin-address-is-a-client.sql](7-admin-address-is-a-client.sql) | An admin whose address is also a client's. That person cannot open a ticket by e-mail. |

## What the status means and what to do

The log stores a code. The admin area shows the sentence.

| `status` | In the admin area | What to do |
|---|---|---|
| `unregisteredEmailAddress`, `unregisteredUser` | The sender's email address is not registered, or a ticket from an unregistered user was blocked. | The department is set to [Clients Only](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-the-support-system/ticket-replies/unregistered-address-errors/). Untick it, or add the address as a contact of the client. |
| `senderNotAuthorized` | The sender is not authorized to interact with the ticket. | Someone outside the ticket replied. Import that one by hand (below), and add the person as a contact or CC. |
| `ticketNotFound` | The system could not find the ticket ID. | The subject lost the ticket number, or [an admin address tried to open a ticket](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-the-support-system/ticket-id-not-found-errors/). See query 7. |
| `deptNotFound` | The system could not find the department. | The department address was in CC or BCC. WHMCS [only accepts it in the To field](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-the-support-system/support-departments/department-not-found-errors/). |
| `blockedEmailLoop`, `rateLimited` | A potential email loop, or too many tickets within 15 minutes. | One address wrote [10 times in 15 minutes](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-the-support-system/ticket-replies/email-loop-errors/). If it is a real client, raise Ticket Reply Email Limit. |
| `reopenViaEmail` | The system stopped a ticket from reopening via email. | [Prevent Email Reopening](https://docs.whmcs.com/9-1/system/general-settings/general-settings-support/) is on and the ticket was closed. |
| `spamSender`, `spamSubject`, `spamPhrase` | Blocked sender, subject or phrase. | An entry in [Spam Control](https://docs.whmcs.com/9-1/support/spam-control/) matched. Query 5 finds clients blocked by address. |
| `autoResponder` | The system prevented an autoresponder from opening a ticket. | Normal for out-of-office replies. WHMCS never accepts mail with an [Auto-Submitted header](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-the-support-system/ticket-replies/auto-submitted-header-errors/). |
| `abortedByHook` | The system did not import the email due to a hook. | A file in `includes/hooks` or an addon stopped it. |
| `rejectedByOperator` | An operator rejected it. | Nothing, somebody decided. |

Older entries keep a sentence instead of a code, such as `Unregistered Email Address` or `Only Replies Allowed by Email`. The second one is the [Pipe Replies Only](https://docs.whmcs.com/9-1/support/support-departments/) box on the department.

## How to get the message back

The text of a refused e-mail is still in WHMCS. Open **Configuration > System Logs > Ticket Mail Import Log**, or the **Blocked Replies** notice on the ticket, click the message and choose [Ignore Error and Import](https://docs.whmcs.com/9-1/support/support-tutorials/view-and-import-blocked-replies/). Read it first: the block on unknown senders is what stops a stranger from writing into a client's ticket. For the same reason, think twice before turning on Allow Insecure Imports.

To hear about held replies on closed tickets, look at **Reopen Existing Tickets on Failed Import** in the same [Support settings](https://docs.whmcs.com/9-1/system/general-settings/general-settings-support/).

## Nothing here and mail is still missing?

Then WHMCS probably never received it, so there is no line to find. Check the forwarder ([piping](https://docs.whmcs.com/9-1/support/email-piping/)) or the mailbox login ([importing](https://docs.whmcs.com/9-1/support/email-importing/)). For importing, the cron has to run too: [cron-not-running](../cron-not-running/). Send the test from an address that is not an admin's.

## Seen on our own installs

We ran the seven queries on two live installs on WHMCS 9.1.

- The Brazilian one tried importing in March 2017. In under a day WHMCS refused 606 of 620 e-mails, 605 of them as `Unregistered Email Address` from 63 senders. Nothing was imported after that. Queries 1 and 4 show it. None of those senders is a client today, so query 2 is empty.
- Query 7 found one admin on each install whose address is also a client account.
- Queries 2, 3, 5 and 6 came back empty on both. Their rows were only seen on synthetic data.

## Limits

- Most codes in the table come from the WHMCS 9.1 admin language file. In a real log we have only seen `ticketNotFound`, `successfulNew` and `Unregistered Email Address`. If your log has another one, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).
- Query 1 counts everything refused, spam included. A big number is not always a problem. Query 2 is.
- Query 4 also lists an import you turned off on purpose.
- Query 5 compares whole addresses. It does not test subject and phrase filters against your clients' messages.
- Query 6 cannot see two forwarders that pipe the same mailbox. That is set on the mail server.

## Test

`../test.sh tickets-not-imported` loads [test/fixture.sql](test/fixture.sql) (synthetic: an e-mail exactly 90 days old and one a second older, a reply imported later, a held reply whose ticket was deleted, an out-of-office reply, a closed account in Spam Control, a client with no e-mail) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Importing from Gmail stopped after an update to WHMCS 9: [before-upgrading-to-9](../before-upgrading-to-9/)
- The other direction, your e-mails do not reach the client: [emails-not-sent](../emails-not-sent/)
- The client writes from another address than the one on file: [client-email-typos](../client-email-typos/) and [client-cannot-log-in](../client-cannot-log-in/)
- Guide: [Find the clients your invoices never reach](https://www.designmastersolutions.com/whmcs-addons/whmcs-client-email-typos/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Our addons do not check tickets. When the same person turns out to have a second account under the other address, [Brasa Duplicate Clients](https://marketplace.whmcs.com/product/9274-brasa-duplicate-clients?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists both and what each one holds.
