# WHMCS discounts that should have ended and did not

A promo code was meant for three months, or you deleted it, and the client still pays the low price. WHMCS keeps the discounted amount on the service itself, so the price can outlive the code. These read-only queries compare what each service pays now with the discount lines on its own invoices.

| Query | What a row means |
|---|---|
| [1-code-gone-price-still-discounted.sql](1-code-gone-price-still-discounted.sql) | The code was deleted or taken off the service, and it still renews at exactly what the last discounted invoice charged. `lost_per_renewal` is the difference from that invoice's price before the discount. |
| [2-limit-used-up-price-still-discounted.sql](2-limit-used-up-price-still-discounted.sql) | The code gave every discount its Recur For allows, later invoices have no discount line, and the low price stayed. A code that is not recurring counts as good for one invoice. |
| [3-more-discounts-than-the-code-allows.sql](3-more-discounts-than-the-code-allows.sql) | One service got the same code on more invoices than Recur For allows today. |
| [4-next-invoice-goes-to-full-price.sql](4-next-invoice-goes-to-full-price.sql) | Not an error: the last discount is already billed, so the next invoice should come at `next_price`. Tell the client before it does. |
| [5-code-attached-price-never-reduced.sql](5-code-attached-price-never-reduced.sql) | The other way round: someone put a recurring code on an existing service, the amount was not recalculated, and the client still pays full price. |

## Why it happens

- **Deleting a code does not end its discount.** WHMCS removes the code from the services that used it, and [its documentation warns](https://docs.whmcs.com/9-0/products/promotions/) that later invoices keep the same price and that it may not reset after the number of times you set. Expire the code instead.
- **Recur For counts the first invoice.** For a discount on the first payment and five renewals, enter 6. Older advice, still [on the forum](https://whmcs.community/topic/255861-first-year-free-then-monthly-billing/), says 5.
- **Raising Recur For applies at once** to every service that already uses the code.
- **Attaching a code changes no price by itself.** You also have to edit Recurring Amount or tick Auto Recalculate on Save. That is query 5.

## Before you raise a price

1. Read the admin notes on the service and ask whoever set it up. A low price is often a promise: one of the two rows on our own install was (see below).
2. If it was a mistake, tell the client the new amount and the date before you change anything.
3. Open the service, set Recurring Amount to the right value and save. An unpaid invoice that already exists keeps the old amount.

For query 5, set the discounted amount the same way, and decide what to do about the invoices already paid in full.

## Limits

- Only products and services. Discounts on add-ons and domains are not checked.
- Queries 1 and 2 list a service only while it pays exactly the last discounted amount. If the quantity, plan, cycle or price changed since, it is not listed: see [old-price-clients](../old-price-clients/).
- Queries 2, 3 and 4 find the code by its name in the invoice line ("Promotional Code: NAME - ..."). A renamed code, or lines edited by hand, are missed.
- Cancelled invoices are not counted as used discounts. WHMCS counts invoice lines, so it may end a discount one invoice earlier than query 4 says.
- Query 5 leaves out services with configurable options and codes of the Price Override and Free Setup types.

## What it found on our own installs

- One of the two: two services. One has renewed at a first-payment-only price since 2019. The other kept 30% off after its code was taken off. The second is written down as agreed in the service notes, and neither price was changed.
- The other: nothing.
- Queries 3, 4 and 5 found nothing on either, so they have only been seen finding rows on the synthetic data. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh discount-not-ended` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as a lifetime code, a cancelled invoice, a price already set back and a domain discount with the same number as a service) and compares each query with `test/expected-N`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- The open invoice does not match the price of the service: [invoice-amount-wrong](../invoice-amount-wrong/)
- Codes that are still open and make orders free: [free-promo-codes](../free-promo-codes/)
- Clients under today's price for any other reason: [old-price-clients](../old-price-clients/)
- Guide: [Find the promo codes that make orders free](https://www.designmastersolutions.com/whmcs-addons/find-free-promo-codes/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Inside the WHMCS admin, for prices and codes: [Brasa Pricing Audit](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) checks the codes and the price list. It does not include these five queries.
