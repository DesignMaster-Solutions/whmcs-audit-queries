# WHMCS configurable options sold but not billed

A configurable option (extra disk, IPs, backup, support level) has its own price for every choice, billing cycle and currency. One cell left at 0.00 gives the option away on that cycle, and a service can keep the option without its price ever reaching the recurring amount. The client list shows neither. These read-only queries do.

| Query | What a row means |
|---|---|
| [1-paid-option-not-billed.sql](1-paid-option-not-billed.sql) | A live service has a paid option selected and renews at exactly the product price. `options_price` is what the options cost today on that cycle, for one unit of the service. |
| [2-option-free-on-one-cycle.sql](2-option-free-on-one-cycle.sql) | A choice costs money on some cycles and 0.00 on another that you sell. `live_services` counts who already has it on the free one. |
| [3-no-price-in-a-currency.sql](3-no-price-in-a-currency.sql) | A choice you charge for in one currency has no price above zero in another one the product is sold in. |
| [4-prices-swap-between-cycles.sql](4-prices-swap-between-cycles.sql) | Two choices change places: 10 GB is cheaper than 20 GB monthly and dearer quarterly. Usually one of the four prices is wrong. |
| [5-option-the-product-no-longer-has.sql](5-option-the-product-no-longer-has.sql) | A live service still stores an option that was deleted, or whose group is not assigned to its product. |

## Why it happens

- **The recurring amount is a saved number.** Changing an option on the client's Products/Services tab does not change it unless [Auto Recalculate on Save](https://whmcs.community/topic/260941-adding-item-to-recurring-order/) is ticked.
- **A new price does not reach old services.** Raising the price of an option changes new orders only.
- **An empty cell is a free option.** Someone fills in Monthly, forgets Annually, and the yearly client gets it at 0.00.
- **Options belong to a group, and the group to products.** Move a service to a product [without that group](https://docs.whmcs.com/9-1/products/configuration-options/configurable-options/) and the stored option is left with nothing behind it.

## What to do with a row

- **Query 1**: check that the client really has the option on the server and that nobody agreed to give it away. Then open the service, tick the recalculate box and save, or type the new Recurring Amount. Tell the client before the next invoice: their bill goes up.
- **Queries 2, 3 and 4**: open the group in Configuration > System Settings > Configurable Options, click the option and correct the price for that cycle and currency. New orders use it right away. Services already sold keep their amount.
- **Query 5**: write down the current Recurring Amount **before** you recalculate. If the option was part of the price, the new total can come out lower. Assign the group to the product if you still sell the option.

## Limits

- Query 1 only lists services that bill exactly the product price of today. A service on an older product price is not listed: see [old-price-clients](../old-price-clients/). Services with a promo code and clients in a discounted group are left out.
- A choice at 0.00 on every cycle, such as "Included", is taken as free on purpose.
- Negative prices are not treated as 0.00. If you typed -1.00 to switch an option off on a cycle, test an order: we have not checked what WHMCS does with it.
- Hidden options and choices are skipped in queries 2 to 4, and so are retired products.
- Setup fees are not compared.

## What it found on our own installs

- One of the two: a client with a 10 GB option that never reached the quarterly amount (query 1); extra disk space at 0.00 per year on five products we sell (query 2); 10 GB dearer than 20 GB on quarterly and semi-annual (query 4); and a service moved to a product without its option group (query 5).
- The other uses options too, and had no rows.
- Query 3 found nothing on either, and no live service there uses a yes/no option, so those two cases have only been seen on the synthetic data. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh configurable-options` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as an option already in the price, a group discount, a yes/no option set to No, a quantity of 0, a hidden choice, a retired product and a cycle nobody sells) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Products and add-ons with a free cycle: [free-billing-cycles](../free-billing-cycles/)
- Products and add-ons with no price in a currency: [currency-missing-prices](../currency-missing-prices/)
- Paid upgrades that were never applied: [upgrades-not-applied](../upgrades-not-applied/)
- Guide: [Is that free billing cycle intentional?](https://www.designmastersolutions.com/whmcs-addons/check-free-billing-cycles/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Inside the WHMCS admin: [Brasa Pricing Audit](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) checks the price list, promo codes, domains and tax, with a link to each record. It also reports paid options with no price row in a currency (query 3). Queries 1, 2, 4 and 5 are not in it.
