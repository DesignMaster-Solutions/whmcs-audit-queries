# WHMCS late fees: charged too early, twice, or never paid

A client pays the invoice and it stays open because of a late fee they never saw. Another gets the fee on the due date itself. A third is a month late and has no fee at all. These read-only queries list the invoices where the late fee went wrong.

| Query | What a row means |
|---|---|
| [1-fee-on-or-before-the-due-date.sql](1-fee-on-or-before-the-due-date.sql) | The client was not late when the fee was added, or paid in time and still has the fee. |
| [2-open-only-because-of-the-fee.sql](2-open-only-because-of-the-fee.sql) | The client paid, and `still_owed` is no more than the late fee. The invoice is open, so the service can still be suspended. |
| [3-paid-but-fee-not-collected.sql](3-paid-but-fee-not-collected.sql) | Marked Paid, but the fee, or `still_owed` of it, never came in and no credit note waived it. |
| [4-more-than-one-fee.sql](4-more-than-one-fee.sql) | Two or more late fees on one invoice. |
| [5-late-with-no-fee.sql](5-late-with-no-fee.sql) | Late fees are on and this invoice went past the limit without one. Last 12 months. |

## How WHMCS adds the fee

- The amount is set in [General Settings > Invoices](https://docs.whmcs.com/9-1/system/general-settings/general-settings-invoices/): Late Fee Type, Late Fee Amount and Late Fee Minimum. WHMCS describes it as a one-time fee. An amount of 0 turns it off.
- The day is set in [Automation Settings](https://docs.whmcs.com/9-0/system/automation/automation-settings/): Add Late Fee Days, the number of days overdue. The daily cron adds the fee.
- One client can be exempt: there is a late fee option in the client's profile.
- On WHMCS 9 the fee is a [debit note](https://docs.whmcs.com/9-1/billing-and-invoicing/credit-and-debit-notes/). The invoice total does not change, the balance does. On older versions the fee is a line on the invoice and is part of the total.

## What to do with each result

- **Query 1**: `days_after_due` = 0 on most rows means Add Late Fee Days is empty or 0. Set it to 1 or more. If the number is negative, someone moved the due date after the fee was added.
- **Query 2**: decide whether you still want the fee. If you do, tell the client what is left and why. If you do not, open the invoice and use Mark Paid: WHMCS 9 closes the balance with a credit note. One way to get here is Mass Payment: a WHMCS 9.0 user [reported on the forum](https://whmcs.community/topic/356504-critical-financial-report-issues-after-updating-to-whmcs-900/) that it charged the original totals without the fees and the services were suspended. We have not reproduced that.
- **Query 3**: look at `paymentmethod`. If one gateway has nearly all the rows, it is accepting the original amount and closing the invoice. That may be what you want. If it is not, talk to whoever maintains that module.
- **Query 4**: if the client paid both, refund or credit one. A fee line plus a debit note most likely means the invoice was open while you upgraded to WHMCS 9; WHMCS lists a fix for late fees at the upgrade in 9.0.1 (case WHMCS-24931). Two lines usually mean the due date was moved and the invoice became late again.
- **Query 5**: check that the Late Fees task runs ([cron-not-running](../cron-not-running/)). Rows older than the day you turned late fees on are expected, and so are invoices whose fee you removed by hand.

To take a fee off an open invoice after you gave the client more time, WHMCS 9 says to cancel the invoice and create a new one without the fee.

## Seen on our own installs

Two live installs, both on WHMCS 9.1:

- Query 1 found 198 invoices on one: Add Late Fee Days is not set there, and the cron adds the fee on the due date. The other had one, from 2019.
- Query 3 found 99 on the first, all from our own gateway module, which accepts the original amount. The other had none.
- Query 4 found 7 on the first: six with two lines, and one with a line and a debit note four days apart.
- Query 5 found 36 on the first and none on the other. We did not look up why each of the 36 has no fee.
- Query 2 found nothing on either, so its rows were only seen on synthetic data.

## Limits

- Fees on WHMCS 9 are found by the text WHMCS writes, "Applied Debit Note for Late Fees". Our installs run in Portuguese and English and both store it in English.
- A fee older than WHMCS 9 has no date of its own, so query 1 only lists it when the invoice was paid by the due date.
- Query 2 does not list an invoice nobody paid. Those are in [unpaid-never-paid](../unpaid-never-paid/).
- Query 3 leaves out invoices with a refund, because giving the fee back looks the same.
- Until December 23, 2026 queries 2 and 3 took credit off twice on invoices from WHMCS 8 or older and missed them. If you ran them before that, run them again.
- No query checks whether the amount of the fee is right.
- Late fees added by a third-party module may use another line type or text and are not seen.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: each case above in the WHMCS 9 and older formats, plus cases that must not match, such as a waived fee, a refunded fee, an exempt client and a mass payment invoice) and compares each query with its expected rows. Then it applies [test/healthy.sql](test/healthy.sql) and every query must return nothing.

## Related

- Invoices whose status does not match the money: [paid-without-payment](../paid-without-payment/)
- Suspended after the client paid: [paid-but-suspended](../paid-but-suspended/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists late fees kept on an invoice paid before the due date, inside the WHMCS admin. It reads fee lines, not WHMCS 9 debit notes, so keep these queries for those.
