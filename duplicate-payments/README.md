# Duplicate payments in WHMCS

A gateway that retries a webhook, a customer who pays the same invoice by card and by PayPal, or a cron that generated the same renewal twice: each one leaves money in WHMCS that should not be there. These three read-only queries find them.

| Query | What a row means |
|---|---|
| [1-same-transaction-id-twice.sql](1-same-transaction-id-twice.sql) | The same gateway transaction ID was recorded more than once, usually a webhook or callback that ran twice. `invoice_ids` lists every invoice it was booked on. |
| [2-paid-more-than-invoice-total.sql](2-paid-more-than-invoice-total.sql) | The invoice received more than its total. `added_later` discounts items added to the invoice after it was created, so a late fee is not reported as an overpayment. Newest first. |
| [3-same-period-on-two-invoices.sql](3-same-period-on-two-invoices.sql) | The same service, addon or domain period sits on two invoices and at least one is still open, so the client is about to pay twice. |

## Before you act

- Run on a copy of the database or with a read-only user.
- Check the gateway first: query 1 may be a single charge recorded twice (fix the WHMCS record) or two real charges (refund in the gateway, then record the refund in WHMCS).
- For query 3, cancel the open duplicate invoice in WHMCS; do not delete invoice items by hand.
- Overpayments that WHMCS already turned into client credit show up in query 2 only when they were not labelled "Overpayment".
- An invoice marked Paid with no payment on it at all is the opposite problem: see [../paid-without-payment](../paid-without-payment/).
- Paid once directly and once through Mass Payment? The money is on two different invoices, so query 2 does not see it: see [../mass-payment](../mass-payment/).
- Two payments a few days apart, one of them by PayPal? A subscription may still be charging next to the new method: see [../paypal-subscriptions](../paypal-subscriptions/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: one charge booked twice, one invoice with a late item, one period on two invoices, plus healthy cases) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- A payment the gateway confirmed and WHMCS never booked: [payment-not-recorded](../payment-not-recorded/)
- An invoice marked Paid twice also moves the due date twice: [skipped-billing-periods](../skipped-billing-periods/)
- Step-by-step guide with the fixes: [Find duplicate payments in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-duplicate-payments/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs the billing checks inside the WHMCS admin and shows how many records each one finds and the amount per currency. It never changes a record.
- The same checks inside the WHMCS admin, with links to each invoice: [Brasa Billing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
