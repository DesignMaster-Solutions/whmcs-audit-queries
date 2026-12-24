# WHMCS exchange rates: prices that do not follow the rate, rates that stopped updating

You sell in two currencies. The rate moved, and the price in the second one is still last year's. Or the rate never updates, or it is still 1.00000, so 100.00 in one currency counts as 100.00 in the other. WHMCS shows none of this on a report. These read-only queries do.

| Query | What a row means |
|---|---|
| [1-currency-with-no-rate.sql](1-currency-with-no-rate.sql) | A second currency at 1.00000 or zero. WHMCS converts nothing. |
| [2-rate-not-updated.sql](2-rate-not-updated.sql) | No rate update in the log for 7 days. `auto_update` on = the cron should be doing it and is not. |
| [3-price-far-from-the-rate.sql](3-price-far-from-the-rate.sql) | A product, add-on, option or domain price more than 10% away from your default price at today's rate. `percent_off` below zero = you charge less in that currency. |
| [4-client-billed-the-default-amount.sql](4-client-billed-the-default-amount.sql) | The client pays in the second currency and renews at the number you charge in the default one. |
| [5-transaction-at-the-wrong-rate.sql](5-transaction-at-the-wrong-rate.sql) | A payment or refund saved with a rate that cannot be right, so income reports add it up wrong. |
| [6-gateway-converts-to-nothing.sql](6-gateway-converts-to-nothing.sql) | A gateway set to convert to a currency that was deleted or has no rate. |

## Two switches, and most people turn on one

System Settings > Automation Settings has two boxes under Currency Auto Update Settings. **Exchange Rates** updates the rate every day. **Product Prices** recalculates your prices with it. With only the first one on, the rate is right and the prices never move. [Both boxes are needed](https://docs.whmcs.com/9-1/payments/currency-tutorials/automatically-update-prices/), and even then only new orders change: existing services keep their amount until you run the Bulk Pricing Updater.

## What to do with a row

1. **Query 1:** enter how much of the second currency [one unit of the default one buys](https://docs.whmcs.com/9-1/payments/currency-tutorials/find-a-base-conversion-rate/).
2. **Query 2:** WHMCS only updates [the currencies on its list](https://docs.whmcs.com/9-1/payments/currencies/#exchange-rates). If yours is not there, type the rate by hand. If it is, click Update Exchange Rates on the Currencies page to see the error, then check the cron ([cron-not-running](../cron-not-running/)).
3. **Query 3:** decide first. A price you set by hand for that market, or rounded to 9.99, is fine. If you want prices to follow the rate, use Update Product Prices. **It rewrites every price in the other currencies**, including the ones you set by hand, so export them or take a backup before.
4. **Query 4:** somebody probably changed the currency on the Profile tab. WHMCS [advises against that](https://docs.whmcs.com/9-1/payments/currency-tutorials/change-a-clients-currency/) once there are invoices, and describes how to move the services to a new client instead. To fix one service, turn on Recalculate on Save and save it. Tell the client if the price changes.
5. **Query 5:** look at the invoice first. Do not edit an old payment before you ask whoever closes your books.
6. **Query 6:** open the gateway and pick a currency in Convert To For Processing, or None.

## Seen on our own installs

We ran the six queries on two live installs on WHMCS 9.1. One sells in two currencies, the other in one.

- The first one had Exchange Rates on and Product Prices off. The rate updated every day and the prices did not follow it.
- Query 3 found six prices there, 10% to 14% above the rate. That is the good direction by luck: the same setup undercharges when the rate moves the other way.
- Query 5 found one entry, a credit note WHMCS kept from a deleted client, saved at 1.00000.
- Queries 1, 2, 4 and 6 came back empty, so those rows were only seen on synthetic data.

## Limits

- Query 2 reads the activity log. If yours keeps fewer than 7 days, every currency is listed. We have not seen what WHMCS logs when you type a rate by hand, so a rate you just typed may still be listed.
- Query 3 compares domains on the 1-year price and leaves out setup fees, domain add-ons and usage prices.
- Query 4 needs the exact number. A promo code, a quantity, an option or an old price hides the row. It covers products, and domains renewed for one year at the standard price.
- Query 5 cannot tell whether a rate other than 1.00000 was right on that day.

## Test

`../test.sh exchange-rates` loads [test/fixture.sql](test/fixture.sql) (synthetic: a price exactly 10% away, one 2 cents away, a client group price, a one-time product with unused cycles, the number of a third currency) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- No price at all in a currency: [currency-missing-prices](../currency-missing-prices/)
- Clients still on the old price in any currency: [old-price-clients](../old-price-clients/)
- Guide: [Find WHMCS prices missing in a currency](https://www.designmastersolutions.com/whmcs-addons/whmcs-currency-missing-prices/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- [Brasa Pricing Audit](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists currencies with no rate and prices over 30% away from it inside the WHMCS admin. It does not check transactions, gateways or whether the rate still updates, so keep queries 2, 4, 5 and 6 for that.
