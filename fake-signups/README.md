# Fake signups and card testing in WHMCS

Bots open account after account with the same mailbox, adding a `+tag` and a new name each time, then try cards on small orders. These read-only queries list the accounts that look like one bot, the days it tried cards, and whether anyone behind them ever paid.

| Query | What a row means |
|---|---|
| [1-one-mailbox-many-names.sql](1-one-mailbox-many-names.sql) | One mailbox behind several clients with different names. Ignores the `+tag` on any provider and the dots on Gmail, so `bot.net+1@gmail.com` and `botnet+2@gmail.com` count as one. |
| [2-three-signups-from-one-ip-in-a-day.sql](2-three-signups-from-one-ip-in-a-day.sql) | Three or more new clients that ordered from the same IP on the day they signed up. |
| [3-days-with-many-declined-payments.sql](3-days-with-many-declined-payments.sql) | Five or more declined payments on one gateway in one day. |
| [4-did-those-accounts-ever-pay.sql](4-did-those-accounts-ever-pay.sql) | Orders and paid invoices of the accounts you paste from query 1 or 2. Orders with nothing paid is what a tester leaves behind. |

## Why query 2 does not use `tblclients.ip`

It looks like the signup IP, but WHMCS overwrites it at every login. On one of our own installs it matched the last login on 190 of 191 clients and the first order on only 47. Grouping by it hides a wave whose accounts logged in again and flags clients who only share an office today. The IP on the order (`tblorders.ipaddress`) does not change, so the query reads the order placed on the signup day. An account that never ordered is not listed: look for it in query 1.

## Before you act

- Run on a copy of the database or with a read-only user.
- A row is a lead, not a verdict. An agency can open one account per customer with `+tags` on its own mailbox, an office shares one IP, and staff placing orders for new clients all day use one IP too. Run query 4 first.
- Do not merge these accounts: a merge keeps their orders and invoices. Close the ones with records you need, delete the empty ones.
- Query 3 depends on your gateway. Stripe logs `Declined`, others log `Failed` or a translated text: check Billing > Gateway Log and add your words to the list.
- To keep new ones out, turn on a captcha for Shopping Cart Checkout and Client Registration under General Settings > Security.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: two waves, plus the ones that must not match: one person with two accounts, dots outside Gmail, clients who share today's login IP but signed up from different ones, two accounts with three orders from one IP, a day with four declines) and compares each query with `test/expected-N`.

## Related

- Who can log in to the WHMCS admin, and logins nobody can explain: [admin-access](../admin-access/)
- Affiliates earning on their own second account: [affiliate-commissions](../affiliate-commissions/)

## Full guide and the addon

- Step-by-step guide: [Find the fake signups in your WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-fake-signups/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Query 1 inside the WHMCS admin, with a link to each client and an e-mail when a new group appears: [Brasa Duplicate Clients on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9274-brasa-duplicate-clients?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). Queries 2 to 4 are SQL only.
