# WHMCS affiliate commissions: paid when they should not be, or missing

An affiliate says a renewal brought no commission. Or you are about to pay one out and want to know that the money behind it is still yours. WHMCS shows this one affiliate at a time. These read-only queries go through all of them.

| Query | What a row means |
|---|---|
| [1-commission-on-money-returned.sql](1-commission-on-money-returned.sql) | The invoice was refunded, charged back, cancelled or opened again, and the commission still stands. |
| [2-same-invoice-twice.sql](2-same-invoice-twice.sql) | One referral earned more than one commission on the same invoice. `still_pending` is the part you can still delete before it clears. |
| [3-affiliate-refers-himself.sql](3-affiliate-refers-himself.sql) | The referred client looks like the affiliate: same account, same phone or same last login IP. |
| [4-pending-that-will-not-clear.sql](4-pending-that-will-not-clear.sql) | A pending commission the affiliate can see and will not get: the service is not Active, it was deleted, or the clearing date passed and the cron did nothing. |
| [5-paid-renewal-without-commission.sql](5-paid-renewal-without-commission.sql) | An active referred service whose latest paid invoice brought no commission. |
| [6-balance-not-explained.sql](6-balance-not-explained.sql) | The balance is not commissions minus withdrawals, or is below zero. |

## Why a commission goes missing

- WHMCS [awards it only if the service is Active](https://docs.whmcs.com/9-1/clients/the-affiliate-system/affiliate-system/) when the payout is due: at once, or at the end of the Affiliate Commission Delay. In any other status the commission is removed and has to be given by hand.
- The affiliate was assigned to the order after it was paid. That order's first commission is [not created on its own](https://docs.whmcs.com/9-1/clients/the-affiliate-system/managing-affiliates/).
- Domains, product add-ons, upgrade orders and invoices created by hand earn no commission. Query 5 looks at services only.

## Before you act

- Query 1: a full refund made in WHMCS [reverses the commission](https://docs.whmcs.com/9-1/clients/the-affiliate-system/affiliate-system/#reversals), and on a partial refund you choose. A row can mean the money went back some other way, such as a chargeback or a refund made at the gateway. If the commission is still pending, delete it in the affiliate's Pending Commissions tab. If it was already credited, lower the balance and tell the affiliate why.
- Query 2: compare the dates in Commissions History before you remove one. Someone may have clicked Manual Payout for an older renewal.
- Query 3 is a lead, not proof. Offices, families and mobile networks share an IP. A web designer who hosts clients under one phone number is a normal affiliate.
- Query 4: fix the service first if the client did pay. If many rows are past the clearing date, the daily cron is the problem: see [cron-not-running](../cron-not-running/).
- Query 5: open the affiliate, find the service in the list of referrals and click [Manual Payout](https://docs.whmcs.com/9-1/clients/the-affiliate-system/managing-affiliates/#paying-commission-for-a-paid-order), once per missed payment. A row is expected if your default commission is 0 or a hook skips it. If the affiliate has a custom rate, check products set to No Commission yourself: this query leaves them out.
- Query 6: a balance typed by hand on the affiliate's page leaves no history row, so ask who changed it before you correct anything. Bonuses given before you changed Affiliate Bonus Deposit show up here too.

## Limits

- Queries 1 and 2 need the invoice number on the commission. Rows with no invoice, such as manual entries, are skipped.
- Amounts are in the affiliate's currency, invoice totals in the client's.
- Both of our own installs have the affiliate system on and not one commission, so all six queries return nothing there. They have only been seen finding rows on the synthetic data. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Stop it from happening again

Set an [Affiliate Commission Delay](https://docs.whmcs.com/9-1/system/general-settings/general-settings-affiliates/) under Configuration > System Settings > General Settings > Affiliates. WHMCS recommends 30 or 60 days, so most refunds and disputes arrive while the commission is still pending. At 0 it can be withdrawn at once.

## Test

`../test.sh affiliate-commissions` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as a reversed commission, a partial refund, a one time payout already made and a renewal a promo code made free) and compares each query with `test/expected-N`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Signups that share a mailbox or an IP: [fake-signups](../fake-signups/)
- Refunded in full and the service still runs: [refunded-still-active](../refunded-still-active/)
- Refunded invoices still marked Paid: [paid-without-payment](../paid-without-payment/)
- Guide: [Find fake signups in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-fake-signups/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these six queries.
