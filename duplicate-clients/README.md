# Duplicate clients in WHMCS

One person on two accounts means split invoices, credit sitting on the account nobody opens and a support history in two places. Comparing e-mails as typed misses most of it. These read-only queries find the same person behind different e-mails, tax IDs written two ways, phones with and without a country code, and providers typed wrong.

| Query | What a row means |
|---|---|
| [1-same-email-as-typed.sql](1-same-email-as-typed.sql) | Two accounts with the same address, ignoring capitals and spaces. WHMCS normally refuses a second account with one address, so it usually comes from an import, the API or an edit by hand. |
| [2-same-gmail-inbox.sql](2-same-gmail-inbox.sql) | One Gmail inbox written with dots or a `+tag`, on two accounts with the same full name. |
| [3-same-tax-id.sql](3-same-tax-id.sql) | One tax ID with and without dots, dashes or slashes. Needs MySQL 8 or MariaDB 10. |
| [4-same-phone-and-last-name.sql](4-same-phone-and-last-name.sql) | Same last name and the same last 10 digits of the phone, so a country code does not hide the match. |
| [5-mistyped-provider.sql](5-mistyped-provider.sql) | `gmial.com`, `hotmail.con` and other typos. That client gets no invoice e-mail and never matches the queries above: search the part before the @ for the other account. Longer list, plus contacts and logins: [../client-email-typos](../client-email-typos/). |

## Why query 2 asks for the same full name

Grouping Gmail addresses without dots and `+tags` is the classic way to find duplicates, and it also catches signup bots, which reuse one inbox with a new name on every account. On our US install that grouping returned 136 groups, and every one was a bot wave: the biggest had 33 accounts. Requiring two accounts with the same first and last name brings it to 0 there. A bot that reused a last name with a new first name stays out too. Those accounts are in [../fake-signups](../fake-signups/): close them, do not merge them.

## Before you merge

- Run on a copy of the database or with a read-only user.
- A row is a lead, not a verdict. A family or an office can share a phone or a tax ID, and two people can have the same name. Open both accounts first.
- Keep the account with the active services and the payment history. Check open invoices, credit and logins on both: [../before-merging-clients](../before-merging-clients/) has the queries.
- Merging (Summary tab > Merge Clients Accounts) cannot be undone. Take a database backup first.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: one pair per query, plus the ones that must not match: a `+tag` outside Gmail, a bot wave with a new name each time, a bot that reused a last name, empty tax IDs, an office sharing a phone, numbers too short to compare) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- Tax IDs that are empty or written wrong, before e-invoicing: [e-invoice-client-data](../e-invoice-client-data/)
- Step-by-step guide: [How to find duplicate clients in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-duplicate-clients/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace), and what to check before merging: [Before you merge two WHMCS clients](https://www.designmastersolutions.com/whmcs-addons/before-merging-clients/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- The same comparisons and more inside the WHMCS admin, with what each account holds, which one to keep and an e-mail when a new group appears. It never merges anything: [Brasa Duplicate Clients on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9274-brasa-duplicate-clients?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
