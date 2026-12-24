# WHMCS price increase not applied to existing clients

Raising a product price in WHMCS changes new orders only. Every active service keeps the recurring amount saved when it was ordered, and the cron never updates it. These read-only queries list who is still on an old price, and how far under today's price each one is.

| Query | What a row means |
|---|---|
| [1-services-under-todays-price.sql](1-services-under-todays-price.sql) | An active service whose recurring amount is under today's price for the same product, billing cycle, quantity and client currency. |
| [2-one-line-per-old-price.sql](2-one-line-per-old-price.sql) | The same rows, one line per old price, with how many services it covers. Each line is one run of the Bulk Pricing Updater. |
| [3-addons-under-todays-price.sql](3-addons-under-todays-price.sql) | An active product add-on billed under today's add-on price for its cycle and the client's currency. |

Left out on purpose: services on a recurring promo code, clients in a group with a discount, free and one-time items, and cycles you no longer sell (there is no price to compare with). A promo code that only cut the first payment does not hide a service.

## Seen on our own installs

Query 1 returns 34 active services on our Brazilian install, on 15 product and old price combinations, and 6 on the US one. Query 3 returns nothing on both. One of the 6 carried a first-payment promo code: our first version of this query skipped every service with a code and missed it.

## Before you act

- Run on a copy of the database or with a read-only user.
- A row can be a price you agreed by hand. Decide who stays before you change anything, and check whether your terms ask for notice.
- To move a whole line of query 2, use Addons > Bulk Pricing Updater, which ships with WHMCS: product, Active status, billing cycle, currency, current price, new price. It cannot be undone, so save the output of query 1 first.
- For one service, tick Auto Recalculate Recurring Price on Save in the client's Products/Services tab and save.
- Invoices already issued keep their amount. A PayPal subscription keeps charging the old amount until the client sets it up again.

Limits: the saved amount includes paid configurable options, so they can hide a gap; [configurable-options](../configurable-options/) finds the ones that never reached it. Query 3 compares add-ons at quantity 1. `tblhosting.qty` needs WHMCS 8 or later.

Price in a second currency that did not follow the exchange rate: [../exchange-rates](../exchange-rates/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: old prices in two currencies, two products with the same name, a 7-seat service, a first-payment code, plus the ones that must not match: a recurring code, a deleted code, a group discount, today's price, one cent under, terminated, free, one-time, a cycle no longer sold) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- The price is right on the service and old on the open invoice: [invoice-amount-wrong](../invoice-amount-wrong/)
- Upgraded and still billed the old product's price: [upgrades-not-applied](../upgrades-not-applied/)
- Low price left behind by a promo code: [discount-not-ended](../discount-not-ended/)
- Step-by-step guide: [Find the WHMCS clients still paying an old price](https://www.designmastersolutions.com/whmcs-addons/whmcs-old-price-clients/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- These three queries are not in the addon. The price list itself (free cycles, missing currency prices, promo codes, domains and tax) is checked inside the WHMCS admin by [Brasa Pricing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). It never changes a price.
