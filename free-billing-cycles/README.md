# WHMCS billing cycles priced at 0.00

In WHMCS a price of 0.00 means free and -1.00 means the cycle is off. A field left blank or a typo while editing a product saves 0.00, and from then on anyone can order that cycle and never pay a renewal. These read-only queries list every product and add-on that still has a free cycle, one row per currency.

| Query | What a row means |
|---|---|
| [1-products-with-a-free-cycle.sql](1-products-with-a-free-cycle.sql) | A product with a cycle at 0.00 and no setup fee in that currency. `free_cycles` names the cycles. A 0.00 cycle with a setup fee charges once on purpose and is left out, so are disabled cycles (-1.00), products set to Free and retired products. One-time products are read on their one price only. |
| [2-addons-with-a-free-cycle.sql](2-addons-with-a-free-cycle.sql) | The same rule for add-ons. An add-on sold on one cycle (Monthly, Annually, One Time...) is checked on that cycle only; Recurring is checked on all six. Add-ons set to Free or Free Account are left out. |

`hidden = 1` rows come last. Hidden does not stop orders: the product still sells through a direct link or an old bookmark. On our own two WHMCS installs, 7 of the 8 product rows were hidden products kept for old clients.

## Before you act

- Run on a copy of the database or with a read-only user.
- A row is a lead, not a verdict: a free trial, a free first month for a partner or an internal product can be free on purpose. Ask whoever owns the catalog.
- To close a cycle you do not sell, set it to -1.00 (the Enable box off) under Configuration > System Settings > Products/Services, in that currency. To charge for it, type the price. Write down the old value first.
- Each currency has its own prices. Fixing USD does not fix the same product in EUR.
- Changing the product price does not change services already sold: WHMCS keeps the recurring amount on each service. Find those with [unbilled-services](../unbilled-services/) and [free-promo-codes](../free-promo-codes/), and tell the client before you start charging.

Configurable options have their own price per cycle and are not read here: see [configurable-options](../configurable-options/).

Every cycle off by mistake, so nobody can order: [product-not-showing](../product-not-showing/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: free monthly, quarterly, triennial and one-time cycles, a hidden product, an add-on on Recurring; plus the ones that must not match: 0.00 with a setup fee, disabled cycles, Free and Free Account, retired items, a one-time product whose unused cycles are 0.00, add-on cycles written as `One Time` and `Semi-Annually`) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- Step-by-step guide: [Is that free billing cycle intentional?](https://www.designmastersolutions.com/whmcs-addons/check-free-billing-cycles/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Inside the WHMCS admin, with a link to each product and a way to mark a free cycle as on purpose: [Brasa Pricing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). It runs both queries as one check, plus products with no price in a currency and setup fees that dodge the recurring price.
