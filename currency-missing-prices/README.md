# WHMCS prices missing in a second currency

When you add a currency, WHMCS does not copy prices into it. Products, add-ons and domain extensions you priced before stay without a price in the new currency, so a client whose account uses it cannot order them, sees them at 0.00, or never gets a renewal invoice. These read-only queries list every gap.

| Query | What a row means |
|---|---|
| [1-items-with-no-price-row.sql](1-items-with-no-price-row.sql) | A product or add-on with no price at all in that currency. Retired items and the ones set to Free are left out. |
| [2-cycles-off-or-free-in-another-currency.sql](2-cycles-off-or-free-in-another-currency.sql) | A billing cycle you sell in the default currency that is disabled (`off_here`) or 0.00 (`free_here`) in another one. One-time products are compared on Monthly only, the column WHMCS uses for them. |
| [3-domain-extensions-with-no-price.sql](3-domain-extensions-with-no-price.sql) | A domain extension with no register or no renew price in that currency. A missing renew price is the dangerous one: domains of clients in that currency are not invoiced for renewal. |

## Before you act

- Run on a copy of the database or with a read-only user.
- Query 1 and 2: open the product (Setup > Products/Services > Pricing tab) or the add-on and fill the currency, or set the cycle to -1.00 if you do not sell it there on purpose. A 0.00 in `free_here` is a free order, not a hidden one.
- Query 3: Setup > Domain Pricing, open the extension and fill register and renew for that currency. If the currency should not sell that extension, remove the extension instead of leaving it unpriced.
- Setup > Currencies > Update Product Prices converts prices that already exist; it does not create the missing rows these queries list.

Every item has a price and the number looks wrong for the rate? [../exchange-rates](../exchange-rates/) compares them.

A product nobody can find or order for another reason: [../product-not-showing](../product-not-showing/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: three currencies, a product without a GBP price, an add-on without EUR, a cycle disabled and one at 0.00 in EUR, a one-time product free in EUR, extensions without renew or any price, plus the ones that must not match: priced everywhere, retired, Free, Free Account, a one-time product whose unused cycles differ, a cycle the default currency does not sell either) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- Step-by-step guide: [Find WHMCS prices missing in a currency](https://www.designmastersolutions.com/whmcs-addons/whmcs-currency-missing-prices/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Currency gaps and cycles that differ between currencies, checked inside the WHMCS admin: [Brasa Pricing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
