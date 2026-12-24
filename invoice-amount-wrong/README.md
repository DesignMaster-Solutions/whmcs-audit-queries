# WHMCS invoice with the wrong amount: old price, old tax rate, totals that do not add up

You raised a price, and the open invoice still asks for the old one. Or the tax rate changed and last week's invoices did not. WHMCS does not go back and change an invoice it already created. These read-only queries list the open invoices to fix before the client pays, and the ones whose total does not match their own lines.

| Query | What a row means |
|---|---|
| [1-service-at-an-old-price.sql](1-service-at-an-old-price.sql) | An open renewal invoice asks for a different amount than the service has now. The promo discount line is already counted. |
| [2-addon-at-an-old-price.sql](2-addon-at-an-old-price.sql) | The same, for add-ons. |
| [3-domain-at-an-old-price.sql](3-domain-at-an-old-price.sql) | The same, for domains. If the registrar costs more than `invoiced`, you pay the rest. |
| [4-open-with-an-old-tax-rate.sql](4-open-with-an-old-tax-rate.sql) | An open invoice uses a tax rate that none of your tax rules has any more. |
| [5-lines-do-not-add-up.sql](5-lines-do-not-add-up.sql) | The lines do not add up to the subtotal. Usually a script, an import or a manual database edit changed one and not the other. |
| [6-total-is-not-subtotal-plus-tax.sql](6-total-is-not-subtotal-plus-tax.sql) | The total is not subtotal plus tax minus credit. |
| [7-tax-does-not-match-the-rate.sql](7-tax-does-not-match-the-rate.sql) | The tax is not the invoice's own rate applied to its own taxed lines. |

Start with queries 1 to 4. The client has not paid those invoices yet.

## Why it happens

- **The price changed after the invoice was created.** WHMCS creates renewal invoices days before the due date. The new price goes to the next one.
- **The tax rate changed.** WHMCS says it in [Change Invoice Tax Rates](https://docs.whmcs.com/9-1/payments/tax-tutorials/change-invoice-tax-rates/): existing invoices keep the old rate.
- **Someone ran an SQL update on the invoices.** The update on that page charges tax on the whole subtotal. If an invoice also has lines without tax, it comes out too high, and query 7 lists it.

## What to do with a row

- **`difference` above 0:** the client is about to pay less than today's price. Below 0: more. You may have promised the old price for this period. If so, leave it.
- **On WHMCS 9:** an invoice cannot be edited after it leaves Draft, unless you turned Invoice Immutability off. Follow [Reissue an Invoice](https://docs.whmcs.com/9-1/billing-and-invoicing/invoicing-tutorials/reissue-an-invoice/): duplicate it, edit the draft, publish it, then cancel the old one. Do not cancel first and stop there: WHMCS will not create that period again ([skipped-billing-periods](../skipped-billing-periods/) finds those).
- **On WHMCS 8:** open the invoice, correct the line and save. WHMCS recalculates the total.
- **Many rows:** try one first. Pay it on a test copy and check that the next due date moves.
- **Queries 5 to 7 on a paid invoice:** do not change the total of an invoice the client already has. Ask your accountant how to correct it.

Prices that are old on the service itself, not only on the invoice, are in [old-price-clients](../old-price-clients/).

## Seen on our own installs

We ran the seven queries on two live installs on WHMCS 9.1 with about 8,800 invoices. All seven came back empty, so the rows were only seen on synthetic data. A first draft of query 1 did list one invoice there: 997.00 on the line, 697.90 on the service. It was right, because a promo discount of 299.10 sits on a line of its own. That is why the query adds both lines.

## Limits

- Queries 1 to 3 look at renewals only. The first invoice may have a setup fee, prorated days or a one-time discount.
- They compare the invoice for the current due date. An older unpaid invoice keeps the price of its own period.
- A discount someone typed as a separate line is not counted. Open the invoice before you change it.
- A domain renewed for more years than usual can show up in query 3. Check `years`.
- Query 4 only knows if the rate still exists in some rule. It does not check that the rate is right for that client's country.
- Queries 5 and 7 allow one cent per line for rounding. Query 7 leaves out invoices with a second tax.
- We did not test usage billing.

## Test

`../test.sh invoice-amount-wrong` loads [test/fixture.sql](test/fixture.sql) (synthetic: prices up and down, promo lines, first invoices, every invoice status, tax added and included, two tax levels, rounding one cent inside and outside the limit) and compares each query with its expected rows. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Services still on last year's price: [old-price-clients](../old-price-clients/)
- Invoices with no tax at all: [tax-not-charged](../tax-not-charged/)
- A promo discount that should have ended: [discount-not-ended](../discount-not-ended/)
- Guide: [Find clients still paying an old price](https://www.designmastersolutions.com/whmcs-addons/whmcs-old-price-clients/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. For prices, promo codes and tax rules: [Brasa Pricing Audit](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace).
