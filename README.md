# WHMCS audit queries

[![test](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/actions/workflows/test.yml/badge.svg)](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/actions/workflows/test.yml)

Read-only SQL that finds billing and client-data problems in a WHMCS database: money booked twice, invoices nobody will pay, services WHMCS never bills, duplicate clients and more. One folder per problem.

Every query here:

- only reads (`SELECT`), never changes a row;
- reads only core WHMCS tables (`tblaccounts`, `tblinvoices`, `tblinvoiceitems`...) and is tested on every push against MySQL 8.0, MariaDB 10.11 and MariaDB 11.4 (the database most cPanel servers run);
- ships with a synthetic fixture and the exact output it must return, checked by `./test.sh` on every push.

**Security, December 2026:** WHMCS fixed a flaw that marks invoices as paid without a payment, and says it is being exploited. Update first, then check whether it was used on you: [cve-2026-138269](cve-2026-138269/). Who can log in to your admin area, and who did: [admin-access](admin-access/).

**Still on WHMCS 8.13 or 9.0?** Support ends on January 31, 2027 and December 31, 2026. What to check before you update to 9.1: [before-upgrading-to-9](before-upgrading-to-9/).

**E-invoicing in 2027?** The clients whose Tax ID, VAT number or address an e-invoice would refuse: [e-invoice-client-data](e-invoice-client-data/).

**Closing the year?** Receivables, client credit and deferred revenue as they were on December 31, even if you only look in January: [year-end-accounting](year-end-accounting/).

## Start here: one paste, 270 checks

Not sure which problem you have? Paste [start-here.sql](start-here.sql) into phpMyAdmin or run `mysql -t your_whmcs_copy < start-here.sql`. It returns one table with how many rows each query finds, problems first:

```
rows_found  query_file
4           duplicate-payments/2-paid-more-than-invoice-total.sql
1           duplicate-payments/1-same-transaction-id-twice.sql
0           unbilled-services/2-no-next-due-date.sql
...
```

(Format example, not real data.) Open the file named in `query_file` to see the rows, and that folder's README for what they mean and how to fix them. On our own two live installs (MariaDB 10.11 and MySQL 9.7) it finished in seconds: of the first 173 checks, 45 had rows on one and 29 on the other.

Twelve queries are left out because a row count says nothing there: `mrr-and-churn/1` and `/2` and `year-end-accounting/1` to `/4` are totals, `tax-not-charged/1` and `free-domain-renewals/3` show settings, `free-domain-renewals/2` lists healthy domains too, and `fake-signups/4` and `before-merging-clients/1` and `/2` need client IDs from you.

## Every folder

| Folder | What it finds |
|---|---|
| [duplicate-payments](duplicate-payments/) | The same payment booked twice, invoices paid above their total, one period billed on two invoices |
| [duplicate-clients](duplicate-clients/) | One person on two accounts: same e-mail, one Gmail inbox written two ways, same tax ID, same phone and last name, mistyped provider |
| [before-merging-clients](before-merging-clients/) | What each of two accounts holds and who logs in, before a merge that cannot be undone; look-alike accounts in different currencies or with money waiting |
| [before-upgrading-to-9](before-upgrading-to-9/) | What can break on the update to WHMCS 9.1: a version out of support, PHP too old, modules WHMCS removed, themes and addons to ask the vendor about, e-mail templates with removed tags, Google mailboxes |
| [admin-access](admin-access/) | Who can get into the WHMCS admin: admins without two-factor, admins and API credentials nobody uses, recent ones you may not recognise, logins by deleted accounts or from a new network, repeated failed logins |
| [affiliate-commissions](affiliate-commissions/) | Affiliate commissions kept after a refund or chargeback, paid twice on one invoice, earned on the affiliate's own account, stuck in pending, missing on a paid renewal, balances the history does not explain |
| [cancellation-requests](cancellation-requests/) | Services still running for free after the client asked to cancel, clients billed or charged after asking, add-ons left active on a cancelled service |
| [card-not-charged](card-not-charged/) | Clients on a card gateway WHMCS cannot charge: no saved card, a card that expires before the renewal, auto charge turned off, overdue with a good card on file |
| [client-email-typos](client-email-typos/) | Clients whose invoices never arrive: misspelled providers, addresses that cannot receive mail, and logins or contacts still wrong after the profile was fixed |
| [client-cannot-log-in](client-cannot-log-in/) | Why a client cannot log in or never gets the password reset: a login on another e-mail than the profile, an account with no owner, an empty password, a login linked to no account, an expired invitation, a banned IP |
| [cron-not-running](cron-not-running/) | Why everything stopped at once: cron no longer called, daily run skipped or dead halfway, days missed, one task left behind |
| [configurable-options](configurable-options/) | Configurable options sold and not billed: selected but missing from the recurring amount, 0.00 on one billing cycle, no price in a currency, prices that swap between cycles, options the product no longer has |
| [currency-missing-prices](currency-missing-prices/) | Products, add-ons and domain extensions with no price in a second currency, cycles disabled or 0.00 there but sold in the default one |
| [e-invoice-client-data](e-invoice-client-data/) | Clients an e-invoice would refuse: Tax ID empty or typed in a custom field, VAT number with no country prefix, tax exempt with no number, incomplete address, a billing contact that drops the company name |
| [exchange-rates](exchange-rates/) | Second-currency money at the wrong rate: a rate still at 1.00000 or no longer updated, prices that did not follow it, clients billed the default number, transactions saved at the wrong rate, gateways converting to a deleted currency |
| [product-not-showing](product-not-showing/) | Why clients cannot find or order something: visible product in a hidden group, out of stock, no price, add-on on no product, groups with no payment method in common, upgrades that lead nowhere |
| [account-credit](account-credit/) | Overdue invoices the client's own credit already pays, "Overpayment" credit with no money behind it, balances the credit log does not explain |
| [cve-2026-138269](cve-2026-138269/) | Signs that the December 2026 WHMCS payment flaw was used on you: unpatched version, orders at zero or below, negative invoices and quantities, new orders and added funds marked Paid with no payment |
| [database-too-big](database-too-big/) | What fills a WHMCS database: the biggest tables, logs kept for years, cron counters that only say 0, debug logging left on, one hook writing the same line thousands of times, heavy saved e-mails, and which tables are safe to trim |
| [discount-not-ended](discount-not-ended/) | Promo discounts that outlived the code: price still low after the code was deleted or used up, more discounts than allowed, clients about to go to full price, codes attached that never lowered the price |
| [domain-not-renewed](domain-not-renewed/) | Domains whose renewal the client paid and that never renewed, the registrar error behind each one, and domains that expire before their next invoice |
| [domain-renewal-price](domain-renewal-price/) | Domains still renewing at an old price, renewals or registrations at 0.00, extensions that cannot be renewed, swapped prices, free transfers |
| [duplicate-invoices](duplicate-invoices/) | Why the second invoice appeared: daily tasks run twice, blank open invoices, service, add-on or domain dates moved with an invoice open |
| [emails-not-sent](emails-not-sent/) | Why a client never got the invoice: e-mail switched off, client opted out, open invoices no e-mail mentions, send errors, mass mail WHMCS gave up on |
| [fake-signups](fake-signups/) | One mailbox behind many client names, signup bursts from one IP, days of declined cards, and whether those accounts ever paid |
| [free-billing-cycles](free-billing-cycles/) | Products and add-ons with a billing cycle priced at 0.00, per currency, hidden ones included |
| [free-domain-renewals](free-domain-renewals/) | Free domains no active plan covers any more: you pay the registrar for nothing, or the domain expires because WHMCS skips the renewal |
| [free-promo-codes](free-promo-codes/) | Promo codes that make orders or every renewal free, and the services already renewing at 0.00 because of one |
| [invoice-amount-wrong](invoice-amount-wrong/) | Open invoices still at the old price or the old tax rate, lines that do not add up to the total, tax that does not match its own rate |
| [invoice-numbers](invoice-numbers/) | The same invoice number on two invoices, numbers missing from the sequence, paid invoices with no number, a counter about to repeat |
| [late-fees](late-fees/) | Late fees charged on the due date or twice, invoices left open only by the fee, fees that never came in, late invoices with no fee |
| [mass-payment](mass-payment/) | Mass Payment leftovers: the extra invoice still open after the originals were paid, the same invoice on several, originals still unpaid or paid twice, credit that never reached the invoice |
| [mrr-and-churn](mrr-and-churn/) | Monthly recurring revenue per currency and churn for the last 12 months, plus what makes them wrong: closed services with no date, active ones that will not pay, one client with too much of the total |
| [not-terminated](not-terminated/) | Overdue accounts WHMCS never removes from the server: termination that fails every day, never tried or turned off, closed in WHMCS but maybe still hosted, trials that never end |
| [old-payment-gateway](old-payment-gateway/) | Invoices, renewals, client profiles and saved cards left on a payment gateway you removed, and clients still on PayPal Basic or PayPal Checkout, which stop in 2027 |
| [old-price-clients](old-price-clients/) | Clients still billed at the old price after an increase: services and add-ons under today's price, grouped for the Bulk Pricing Updater |
| [ordered-twice](ordered-twice/) | The same thing sold twice and billed twice: two plans, two domain records or two copies of an add-on for one site, an old plan never closed after a bigger one was ordered, a pending copy still asking for payment |
| [overdue-not-suspended](overdue-not-suspended/) | Why an overdue client is still online: suspension off, refused by the server module, an override with no end date, an unpaid invoice the due date hides, an add-on nobody pays for |
| [paid-but-pending](paid-but-pending/) | Services, add-ons and domains the client paid for that never left Pending, and the setup or registrar error behind each one |
| [paid-but-suspended](paid-but-suspended/) | Services suspended after the client paid, suspended with no invoice left to pay, overdue ones the cron could not suspend |
| [paid-without-payment](paid-without-payment/) | Invoices whose status does not match the money: marked Paid with no payment, closed by a credit note, refunded and still Paid, cancelled or open after the client paid |
| [payment-not-recorded](payment-not-recorded/) | The client paid and the invoice is still unpaid: notifications WHMCS refused, charges completed and never booked, a gateway gone quiet, bank debits stuck in Payment Pending, money short or on no invoice |
| [paypal-subscriptions](paypal-subscriptions/) | PayPal subscriptions that outlived the service: still stored on closed items, left behind after a switch to card, payments with no invoice, old amount after a price change, stopped without anyone noticing |
| [refunded-still-active](refunded-still-active/) | Services, add-ons, domains and upgrades still active after a full refund or chargeback, refunded deposits the client can still spend, refunds recorded twice |
| [ssl-not-issued](ssl-not-issued/) | SSL certificates the client paid for and never got: not configured, stuck in validation, never ordered, issued but not on the site; SSL, backup and other renewals paid and refused by the module |
| [tax-not-charged](tax-not-charged/) | Why invoices go out without tax: the switch, rules that never match, two rules for one place, paid items with Apply Tax off |
| [skipped-billing-periods](skipped-billing-periods/) | The next due date jumped past periods nobody paid: holes between invoices, invoices marked Paid twice, a cancelled invoice that will not come back |
| [tickets-not-imported](tickets-not-imported/) | Client e-mails that never became a ticket: refused by reason, from known clients, replies held back from a ticket, an import that went silent, clients in Spam Control, departments on one mailbox |
| [unbilled-services](unbilled-services/) | Active services, add-ons and domains WHMCS never invoices: no open invoice, empty or far-off due date, add-ons whose service was deleted |
| [unpaid-never-paid](unpaid-never-paid/) | Old open invoices nobody will pay: closed or inactive clients, over a year late, due before they were created |
| [upgrades-not-applied](upgrades-not-applied/) | Upgrades the client paid for that never happened: still pending, back on the old plan, refused by the server, renewing at the old price, applied and never paid |
| [wrong-server](wrong-server/) | Services with no server, a deleted or disabled one, or one of another module, plans whose next order has no server, full servers, two services on one account |
| [usage-not-billed](usage-not-billed/) | Usage nobody pays for: accounts over their disk or bandwidth, overages and metrics that never reach an invoice, usage WHMCS stopped reading, accounts still on the server after the service was cancelled |
| [work-not-billed](work-not-billed/) | Billable items and accepted quotes that never became an invoice: left on "don't invoice", missed by the cron, waiting for a renewal that is not coming, on a cancelled invoice |
| [year-end-accounting](year-end-accounting/) | What your accountant asks for on December 31: receivables and client credit as they were that day, a 12-month rollforward, deferred revenue, and the invoices whose dates would make it wrong |

Chasing a problem none of these catches? [Request a check](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=request-a-check.yml) in plain words, no SQL needed. A query errors or lists the wrong rows on your database? [Tell us here](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## How to run safely

1. Run on a copy of the database, or a read-only MySQL user. Never on a production primary during peak hours.
2. Paste the query into phpMyAdmin, Adminer or `mysql`. If your tables use a prefix other than `tbl`, replace it.
3. A row is a lead, not a verdict. Open the invoice or client in the WHMCS admin before you refund, cancel or merge anything, and fix it through WHMCS (Add Payment, Refund, Cancel) so the transaction log stays consistent. Do not delete rows from `tblaccounts` by hand.

## Run the tests

```sh
./test.sh                                        # local MySQL as root
./test.sh late-fees                              # one folder
MYSQL="mysql -h 127.0.0.1 -u root -proot" ./test.sh
```

After changing a query, rebuild the summary with `./build-start-here.sh > start-here.sql`; the test fails if it is out of date or counts wrong.

Each folder's `test/fixture.sql` creates only the columns the queries read, with one broken and one healthy case per query. No real client data lives in this repository.

## Rather see it inside WHMCS?

These queries come from the guides at [designmastersolutions.com/whmcs-addons](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). The same checks, plus many more, run inside the WHMCS admin as addons, with a link to each record and a CSV export:

- [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free): runs the billing checks and shows how many records each one finds and the amount per currency, without the list of records.
- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace): payments, invoices, credit, suspensions and unbilled items.
- [Brasa Duplicate Clients](https://marketplace.whmcs.com/product/9274-brasa-duplicate-clients?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace): duplicate and fake client accounts before you merge.
- [Brasa Pricing Audit](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace): prices, promo codes, taxes and currencies.

## License

MIT. Maintained by [Design Master Solutions](https://www.designmastersolutions.com/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace).
