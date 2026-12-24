# Before you merge two WHMCS clients

Merge Clients Accounts moves invoices, services, transactions and tickets into one account, and there is no undo. These read-only queries show what each account holds, who logs in to it, and which groups of look-alike accounts should not be merged at all.

| Query | What it shows |
|---|---|
| [1-what-each-account-holds.sql](1-what-each-account-holds.sql) | The two accounts side by side: status, currency, credit, services, domains, unpaid invoices, saved cards, open tickets. **Put your two client IDs on the first line.** |
| [2-who-logs-in.sql](2-who-logs-in.sql) | Every login that reaches each account, owner first. **Put your two client IDs on the first line.** Needs WHMCS 8 or newer. |
| [3-different-currencies.sql](3-different-currencies.sql) | Accounts with the same mailbox or tax ID in different currencies. Do not merge these. |
| [4-money-waiting.sql](4-money-waiting.sql) | Accounts with the same mailbox or tax ID where one holds credit or an unpaid invoice, with what each one holds. |

Queries 3 and 4 need MySQL 8 or MariaDB 10. To find the duplicates first, start with [../duplicate-clients](../duplicate-clients/).

## Same e-mail does not mean same client

Look at `names` in queries 3 and 4: how many different full names the group has. When it equals `accounts`, every account has its own name.

On our Brazilian install query 4 returns two groups, one with two accounts and one with three, and in both every account has a different name. That points to different clients behind a shared mailbox, and merging them would hand one person's services and invoices to another. Our US install returns none. Those groups are listed last for that reason.

## Which way round to merge

1. Keep the account with the active services, the saved card and the payment history. Query 1 puts them side by side.
2. Read the logins in query 2. Whoever logs in to the account you remove should be allowed to see the one you keep. A row with no login means nobody can get in to that account today.
3. The same login on both accounts means the client can already switch between them. Ask whether a merge is still needed.
4. Settle open invoices and credit you do not want mixed.
5. Take a database backup, then merge from the client's Summary tab.
6. Run query 1 again. The kept account should hold the sum of both.

Accounts whose owner cannot log in are often why a second one exists: [../client-cannot-log-in](../client-cannot-log-in/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: one pair for queries 1 and 2, a pair that shares only a tax ID, a pair in two currencies, plus the ones that must not match: two accounts with no e-mail, a placeholder tax ID made of zeros, a dot outside Gmail, a duplicate with no money on it) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- Step-by-step guide: [What to check before you merge two WHMCS clients](https://www.designmastersolutions.com/whmcs-addons/before-merging-clients/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- The duplicate groups inside the WHMCS admin, with what each account holds and which one to keep. It never merges anything: [Brasa Duplicate Clients on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9274-brasa-duplicate-clients?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
