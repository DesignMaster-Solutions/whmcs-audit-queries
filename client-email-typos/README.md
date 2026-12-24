# Clients your WHMCS invoices never reach

A client who typed `gmail.con` at signup gets no invoice, no overdue notice and no suspension warning, and WHMCS logs every one of those e-mails as sent. These read-only queries find mistyped addresses on client profiles, on contacts and on logins.

| Query | What a row means |
|---|---|
| [1-mistyped-provider.sql](1-mistyped-provider.sql) | A client on one of 80 misspelled provider domains (Gmail, Hotmail, Outlook, Yahoo, iCloud and the big Brazilian ones), with active services and unpaid invoices first. |
| [2-cannot-receive-mail.sql](2-cannot-receive-mail.sql) | An address nothing can be delivered to: empty, no dot after the @, a space, a comma, two dots in a row. Needs MySQL 8 or MariaDB 10. |
| [3-same-mailbox-two-domains.sql](3-same-mailbox-two-domains.sql) | The same name before the @ and the same last name at two domains. This is how a misspelled company domain shows up, which no list of typos can have. |
| [4-contacts-and-logins.sql](4-contacts-and-logins.sql) | The domains of query 1 on a contact or a login user. `profile_email` is what the client's Profile tab says. Needs WHMCS 8 or newer. |

## The login keeps the typo after you fix the profile

Since WHMCS 8 the address that gets the invoices (the client's Profile tab) and the address that logs in (the user) are two records. Correct the first and the second can stay wrong: the client gets invoices again, but asks for a password reset and it never arrives.

On our Brazilian install query 1 returns nothing, because the profiles had been corrected. Query 4 returns two clients whose login is still on `gmail.com.br`. On our US install queries 1 and 4 return the same two inactive clients.

## How to fix a row

1. Confirm the right address with the client by phone or in a ticket. A domain you have never seen can be a real one.
2. Profile: edit Email Address on the client's Profile tab and save.
3. Login: open the user in Manage Users and change the e-mail there too.
4. Contact: edit it on the client's Contacts tab. `gets_invoices` = 1 means invoices were being sent to that address.
5. Resend the unpaid invoices from the client's Invoices tab.

A row in query 3 can also be a person who changed job or provider. Open both accounts, and read [../duplicate-clients](../duplicate-clients/) before you merge them: a merge cannot be undone.

Login on another address, not a misspelled one? [../client-cannot-log-in](../client-cannot-log-in/) compares the two for every client.

The client writes to you and no ticket appears? [../tickets-not-imported](../tickets-not-imported/) shows what WHMCS refused.

Address right and still no invoice? [../emails-not-sent](../emails-not-sent/) finds what WHMCS never sent.

A client who never got the card expiry notice may also have no card left to charge: [../card-not-charged](../card-not-charged/) lists them.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: each kind of typo, plus the ones that must not match: a real .com.br provider, an international domain, two companies that both use `info@`, accounts with no last name, a healthy contact) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- Step-by-step guide: [Find the clients your invoices never reach](https://www.designmastersolutions.com/whmcs-addons/whmcs-client-email-typos/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- The second account a client opened after a typo, matched to the first one inside the WHMCS admin, with what each account holds. It never merges or edits a client: [Brasa Duplicate Clients on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9274-brasa-duplicate-clients?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
