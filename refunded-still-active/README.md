# WHMCS refund issued, service still active

You refund an invoice or lose a chargeback, and the client keeps the hosting until the next due date. WHMCS suspends by due date, not by invoice status, and a refund does not move that date unless someone ticks one box. These read-only queries list what is still running on money you gave back.

| Query | What a row means |
|---|---|
| [1-service-still-active.sql](1-service-still-active.sql) | The last period paid was refunded in full and the service is still Active until `next_due_date`. One-time products have no date. |
| [2-addon-still-active.sql](2-addon-still-active.sql) | The same for add-ons. `service_status` tells you if the service under it is already gone. |
| [3-domain-kept-after-refund.sql](3-domain-kept-after-refund.sql) | A registration, transfer or renewal was refunded and the domain is still Active, with nothing to bill before `next_due_date`. |
| [4-upgrade-kept-after-refund.sql](4-upgrade-kept-after-refund.sql) | The upgrade was refunded and the service is still on the bigger plan. |
| [5-add-funds-refunded-credit-kept.sql](5-add-funds-refunded-credit-kept.sql) | A deposit was refunded and the client can still spend it. `at_risk` is how much of it is left on the balance. |
| [6-refunded-more-than-received.sql](6-refunded-more-than-received.sql) | More went out than came in: a refund recorded twice, or a refund and a chargeback on one payment. |
| [7-reversal-actions-off.sql](7-reversal-actions-off.sql) | A reversal setting that is off, so the box in the refund form does less than you expect. |

In queries 1 to 3, `maybe_replaced_by` is a later paid invoice of the same client with the same total. Open it first: someone may have refunded and billed again by hand.

## Why it happens

- **A refund only moves money.** The due date goes back only if you tick [Reverse Payment](https://docs.whmcs.com/9-1/billing-and-invoicing/invoice-management/) in the Refund tab, and only if [Change Due Dates](https://docs.whmcs.com/9-1/payments/payment-reversals/) is on under Configuration > System Settings > Automation Settings.
- **Domains and custom lines are never reversed.** WHMCS says so: you must act on them by hand.
- **Stripe disputes are not reversed for you.** WHMCS [shows the dispute](https://docs.whmcs.com/9-1/payments/disputes/), but its Stripe module does not support automatic payment reversals.
- **A refund made in the gateway panel may never reach WHMCS.** One host [found that out with Stripe](https://whmcs.community/topic/305642-refund-stripe-side/).

## What to do with a row

- **Queries 1 and 2**: was the refund a goodbye or a courtesy? Goodbye: cancel the service or add-on, and terminate the account if the data can go. Still a client: set Next Due Date back to `period_starts`, so WHMCS bills that period again. If automatic suspension is on, a date in the past can suspend the service on the next cron run, so tell the client first.
- **Query 3**: check the domain at the registrar before anything else. You have probably paid for the year. Decide with the client who keeps it, then turn off auto renew or bill it on a new invoice.
- **Query 4**: move the service back to `old_product` and check the recurring amount, or bill the difference again.
- **Query 5**: remove the deposit on the client under Billing > Credit, with the invoice number in the description.
- **Query 6**: compare with the gateway. If only one refund went out, the second record is wrong. If two did, you paid twice.
- **Query 7**: turn the action on, then tick Reverse Payment on the next refund that should end the service.

## Limits

- Only full refunds. A partial refund is usually a courtesy and is not listed.
- A refund that WHMCS never recorded cannot be seen here. Export the refunds and disputes from the gateway and compare.
- A later paid invoice for the same service, add-on or domain takes it off the list, even if the refunded period was never paid.
- An invoice paid partly with the client's credit is listed only when its status is Refunded.
- Query 4 covers product upgrades, not configurable option or add-on upgrades.
- Query 5 does not see a deposit that was spent before the refund.
- A replacement invoice typed by hand has no link to the service. That is why the row stays, with `maybe_replaced_by` filled in.

## What it found on our own installs

- One domain on one install. The client paid in full, asked to pay in three installments, and we refunded and billed it again by hand the same day. `maybe_replaced_by` pointed to the paid invoice, so nothing was lost.
- The other six queries, and all seven on the other install, returned nothing. We have few refunds, so those cases have mostly been seen on synthetic data. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh refunded-still-active` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as a partial refund, a refund followed by a new payment, a due date already moved back, a period paid on another invoice and WHMCS 9 credit notes) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Refunded in full and the invoice still says Paid: [paid-without-payment](../paid-without-payment/)
- Affiliate commission kept after the refund: [affiliate-commissions](../affiliate-commissions/)
- Asked to cancel and still running: [cancellation-requests](../cancellation-requests/)
- Closed in WHMCS and maybe still on the server: [not-terminated](../not-terminated/)
- Guide: [Find duplicate payments in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-duplicate-payments/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace), including credit after a refund
- Inside the WHMCS admin: [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) checks payments, invoices, credit and unbilled items, with a link to each record. The seven queries here are not in it.
