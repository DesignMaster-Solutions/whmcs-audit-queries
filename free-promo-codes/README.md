# WHMCS promo codes that make orders free

A test code at 100% that nobody deleted keeps working for anyone who finds it, and a recurring one takes every renewal too. These read-only queries list the codes that are still open and the services they have already made free.

| Query | What a row means |
|---|---|
| [1-100-percent-codes-anyone-can-use.sql](1-100-percent-codes-anyone-can-use.sql) | A percentage code at 100% or more with no use limit and no end date in the past. A far-off end date counts as no limit. `recurring = 1` with `recurfor = 0` means it also zeroes every renewal. |
| [2-lifetime-discounts-50-percent-or-more.sql](2-lifetime-discounts-50-percent-or-more.sql) | A recurring code of 50% to 99% with no end: half or more of every renewal, for as long as the service lives. 100% codes are already in query 1. |
| [3-services-renewing-at-zero-because-of-a-code.sql](3-services-renewing-at-zero-because-of-a-code.sql) | Active or suspended services ordered with the code that now renew at 0.00. Shows whether a code has already cost you renewals. Free and one-time services are left out. |

## Before you act

- Run on a copy of the database or with a read-only user.
- A row is a lead, not a verdict: a partner, a staff account or a holiday offer can be free on purpose. Ask whoever created the code.
- Query 1 with a value in `requires`: WHMCS accepts the code only when the cart also has one of those products. If they all cost money, it is a "buy X, get Y free" bundle and every order still brings a payment. Check their prices before you close it.
- To stop a code, do not delete it: deleting removes the record of who used it. It also leaves the discounted price on every service that had the code: [discount-not-ended](../discount-not-ended/) lists them. Under Configuration > Promotions, set the expiration date to today or the maximum uses to the current uses.
- Expiring the code does not fix query 3. WHMCS stores the recurring amount on each service when it is ordered: change the recurring amount on the service itself, and tell the client first if the discount was promised.
- Fixed amount and price override codes are not here. They are free only when they cover the price, which depends on the product, the cycle and the currency, so plain SQL cannot decide it. Compare each one with the prices it applies to.
- Checking whether the December 2026 WHMCS security flaw was used on you: [cve-2026-138269](../cve-2026-138269/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: the open codes, plus the ones that must not match: a code with a use limit, one that expired yesterday, 60% for three renewals only, 60% on the first payment only, a 10% lifetime code, a fixed amount; and services that are cancelled, free, one-time or had their price set back by hand) and compares each query with `test/expected-N`.

## Full guide and the addon

- Step-by-step guide: [Find the promo codes that make orders free](https://www.designmastersolutions.com/whmcs-addons/find-free-promo-codes/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Inside the WHMCS admin, with a link to each code and an e-mail when a new one appears: [Brasa Pricing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). It runs queries 1 and 2 as checks, leaves out bundles whose required products all cost money, and also prices fixed amount and price override codes against each product's first payment. Query 3 is SQL only.
