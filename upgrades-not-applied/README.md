# WHMCS upgrade paid but not applied: clients still on the old plan or the old price

The client paid for the bigger plan and nothing changed. Or the plan changed and the renewal still comes at the old price. WHMCS has no report for either. These read-only queries go through every upgrade and downgrade order and list the ones that did not end well.

| Query | What a row means |
|---|---|
| [1-paid-still-pending.sql](1-paid-still-pending.sql) | Paid, or nothing to pay, and WHMCS never marked the upgrade as completed. `already_there` = `yes` means the service is on the new product anyway and only the record is stuck. |
| [2-completed-but-on-the-old-product.sql](2-completed-but-on-the-old-product.sql) | The latest upgrade is marked Completed and the service is on the product it left. |
| [3-change-package-failed.sql](3-change-package-failed.sql) | The server refused the last Change Package. WHMCS can show the new plan while the account keeps the old limits. `last_error` is the reason. |
| [4-new-product-at-the-old-price.sql](4-new-product-at-the-old-price.sql) | On the new product, renewing at exactly the price of the old one. After an upgrade you lose the difference; after a downgrade the client is overcharged. |
| [5-ordered-and-never-paid.sql](5-ordered-and-never-paid.sql) | Ordered 7 days ago or more, not paid, not applied. |
| [6-applied-and-never-paid.sql](6-applied-and-never-paid.sql) | Marked Completed, had a price, and was never paid. |

## How WHMCS handles an upgrade

- The client pays the difference for the rest of the cycle, and the next due date does not move ([Upgrades and Downgrades](https://docs.whmcs.com/9-0/products/upgrades-and-downgrades/)).
- The package changes [when the client pays the upgrade invoice](https://whmcs.community/topic/248025-upgradedowngrade-package-cpanel/), not when the order is placed.
- If the renewal invoice is generated first, WHMCS cancels the unpaid upgrade order and renews the old plan. The client has to order again ([same page](https://docs.whmcs.com/9-0/products/upgrades-and-downgrades/), Order Handling).
- The result goes to the Activity Log: `Module Change Package Successful - Service ID: 12`, or `Module Change Package Failed - Service ID: 12 - Error: ...`.

## What to do with each result

- **Query 1**: with `already_there` = `no`, open the service in the client's Products/Services tab, pick the product the client paid for, save, and click Change Package under Module Commands. Check the recurring amount and the billing cycle before you save. For option and add-on upgrades the column is empty: compare the order with the service by hand.
- **Query 2**: search the Activity Log for the service ID first. `Product/Service changed from ... to ...` with an admin's name means someone moved it back, maybe because the client asked. No such line: treat it like query 1.
- **Query 3**: fix the cause in `last_error` (a wrong username, a package name that does not exist on the server, a failed login), then click Change Package again.
- **Query 4**: correct the recurring amount on the service. An open renewal invoice keeps the amount it was created with. If the client was overcharged after a downgrade, check the invoices already paid too.
- **Query 5**: ask the client if they still want it. An `invoice_status` of `Cancelled` can be the renewal rule above: the client may think the upgrade is on its way.
- **Query 6**: look for a payment outside WHMCS, or a manual change by your team. If the amount is still due, bill it.

## Seen on our own installs

Two live installs, both on WHMCS 9.1. One has 120 upgrades and downgrades since 2011; the other has none, so every query is empty there.

- Query 1: one 0.00 cycle change from 2022, without an order. The service was already right.
- Query 2: one client who paid for a bigger plan in February 2026. The Activity Log shows our team moved the service back by hand a month later.
- Query 3: one hosting account. In April 2026 the server refused the change because the username in WHMCS had a typo. Four days later someone fixed the username, and Change Package was never run again.
- Query 6: two small upgrades, from 2018 and 2021, applied while their invoices were never paid. Those invoices have since been deleted.
- Queries 4 and 5 found nothing, so their rows were only seen on synthetic data.

## Limits

- Query 4 compares with today's price list. If the old product's price changed after the client signed up, the amounts no longer match and the row is missed; [old-price-clients](../old-price-clients/) compares every service with the current price of its own product instead. Paid configurable options, included in the recurring amount, also hide a row.
- Query 2 looks at the product only. An upgrade that changed just the billing cycle, or a configurable option, is not compared.
- Our data has product and configurable option upgrades. The table also allows the types `service` and `addon`, which we only tested on synthetic rows.
- Query 3 reads the Activity Log. If yours is pruned, older failures are gone.
- No query connects to your server. An account whose limits were changed directly in cPanel or Plesk does not show up here.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: each case above plus cases that must not match, such as a client who went up and later came back down, a refusal followed by a success, two products with the same price, and an add-on with the same ID as a service) and compares each query with its expected rows. Then it applies [test/healthy.sql](test/healthy.sql) and every query must return nothing.

## Related

- The client ordered the bigger plan as a new service and still pays for the old one: [ordered-twice](../ordered-twice/)
- New orders paid and never set up: [paid-but-pending](../paid-but-pending/)
- Clients left on an old price after an increase: [old-price-clients](../old-price-clients/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- [Brasa Pricing Audit](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) checks the price list your upgrades are charged from: free cycles, missing prices in a currency, promo codes. It does not check upgrade orders, so keep these queries for those.
