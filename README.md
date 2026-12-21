# WHMCS audit queries

Read-only SQL that finds billing and client-data problems in a WHMCS database: money booked twice, invoices nobody will pay, services WHMCS never bills, duplicate clients and more. One folder per problem.

Every query here:

- only reads (`SELECT`), never changes a row;
- reads only core WHMCS tables (`tblaccounts`, `tblinvoices`, `tblinvoiceitems`...) and is tested on MySQL 8 and 9;
- ships with a synthetic fixture and the exact output it must return, checked by `./test.sh` on every push.

| Folder | What it finds |
|---|---|
| [duplicate-payments](duplicate-payments/) | The same payment booked twice, invoices paid above their total, one period billed on two invoices |
| [duplicate-clients](duplicate-clients/) | One person on two accounts: same e-mail, one Gmail inbox written two ways, same tax ID, same phone and last name, mistyped provider |
| [domain-renewal-price](domain-renewal-price/) | Domains still renewing at an old price, renewals or registrations at 0.00, extensions that cannot be renewed, swapped prices, free transfers |
| [duplicate-invoices](duplicate-invoices/) | Why the second invoice appeared: daily tasks run twice, blank open invoices, service, add-on or domain dates moved with an invoice open |
| [fake-signups](fake-signups/) | One mailbox behind many client names, signup bursts from one IP, days of declined cards, and whether those accounts ever paid |
| [free-billing-cycles](free-billing-cycles/) | Products and add-ons with a billing cycle priced at 0.00, per currency, hidden ones included |
| [free-promo-codes](free-promo-codes/) | Promo codes that make orders or every renewal free, and the services already renewing at 0.00 because of one |
| [paid-but-suspended](paid-but-suspended/) | Services suspended after the client paid, suspended with no invoice left to pay, overdue ones the cron could not suspend |
| [tax-not-charged](tax-not-charged/) | Why invoices go out without tax: the switch, rules that never match, two rules for one place, paid items with Apply Tax off |
| [unbilled-services](unbilled-services/) | Active services, add-ons and domains WHMCS never invoices: no open invoice, empty or far-off due date, add-ons whose service was deleted |
| [unpaid-never-paid](unpaid-never-paid/) | Old open invoices nobody will pay: closed or inactive clients, over a year late, due before they were created |

Open an issue with the problem you are chasing and the query that would have caught it.

## How to run safely

1. Run on a copy of the database, or a read-only MySQL user. Never on a production primary during peak hours.
2. Paste the query into phpMyAdmin, Adminer or `mysql`. If your tables use a prefix other than `tbl`, replace it.
3. A row is a lead, not a verdict. Open the invoice or client in the WHMCS admin before you refund, cancel or merge anything, and fix it through WHMCS (Add Payment, Refund, Cancel) so the transaction log stays consistent. Do not delete rows from `tblaccounts` by hand.

## Run the tests

```sh
./test.sh                                        # local MySQL as root
MYSQL="mysql -h 127.0.0.1 -u root -proot" ./test.sh
```

Each folder's `test/fixture.sql` creates only the columns the queries read, with one broken and one healthy case per query. No real client data lives in this repository.

## Rather see it inside WHMCS?

These queries come from the guides at [designmastersolutions.com/whmcs-addons](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). The same checks, plus many more, run inside the WHMCS admin as addons, with a link to each record and a CSV export:

- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace): payments, invoices, credit, suspensions and unbilled items.
- [Brasa Duplicate Clients](https://marketplace.whmcs.com/product/9274-brasa-duplicate-clients?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace): duplicate and fake client accounts before you merge.
- [Brasa Pricing Audit](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace): prices, promo codes, taxes and currencies.

## License

MIT. Maintained by [Design Master Solutions](https://www.designmastersolutions.com/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace).
