# WHMCS invoice marked Paid without a payment

The invoice says Paid, the service runs, and the money is not in the income report. Or it is the other way round: the client paid and the invoice is Cancelled or still open. These read-only queries list the invoices whose status does not match the money booked on them.

| Query | What a row means |
|---|---|
| [1-paid-with-no-money.sql](1-paid-with-no-money.sql) | Paid, with a total above zero and nothing booked: no payment, no credit note. `marked_paid_on` empty = WHMCS has no paid date either. |
| [2-closed-by-a-credit-note.sql](2-closed-by-a-credit-note.sql) | WHMCS 9 only. A credit note closed the invoice, not a payment. `received` is what came in, `credit_note` is the part no money covers. |
| [3-paid-for-less-than-the-total.sql](3-paid-for-less-than-the-total.sql) | Paid, but the payments add up to less than the total and no credit note explains the gap. |
| [4-paid-but-all-refunded.sql](4-paid-but-all-refunded.sql) | Still Paid although every payment was refunded or charged back. The service keeps running as if the client had paid. |
| [5-cancelled-with-money-on-it.sql](5-cancelled-with-money-on-it.sql) | Cancelled, and `still_held` of the client's money was never given back. |
| [6-open-but-already-paid.sql](6-open-but-already-paid.sql) | Still open although the payments cover it. Reminders, late fees and suspension keep running against a client who paid. |

## Why Mark Paid hides income on WHMCS 9

On WHMCS 9, marking an invoice as paid while it still has a balance [creates a credit note for that balance](https://docs.whmcs.com/9-0/billing-and-invoicing/credit-and-debit-notes/). It does not record a payment. So if a client pays by bank transfer and someone clicks **Mark Paid**, the invoice closes and the money never shows up as a transaction. Use **Add Payment** on the invoice instead, with the date, the amount and the bank reference.

## Seen on our own installs

- Query 2 found 84 invoices on one install and none on the other. All 84 had no gateway payment at all.
- Query 1 found one invoice on one install and two on the other. We looked both of those up at the gateway: one had been charged and the transaction never reached WHMCS, the other had no matching charge.
- Query 5 found one invoice: the card was charged, the invoice was cancelled three weeks later, and the gateway shows no refund. It was not owed to the client after all: they had disputed the charge three days after the cancellation, we lost, and the bank had already returned the money. WHMCS had no record of the dispute.
- Queries 3, 4 and 6 returned nothing on either.

## Before you act

- Run on a copy of the database or with a read-only user.
- A row is a question, not proof that nobody paid. Look for the amount at the gateway and in the bank statement around `marked_paid_on` first.
- Rows from queries 1 and 2, money found: WHMCS does not let you add a payment from the invoice once it is Paid, Refunded or Cancelled. Add it under Billing > Transactions, then check that the client did not end up with credit they should not have. If the period is already closed for tax, ask your accountant before you add anything.
- Rows from queries 1 and 2, no money found: it may be a courtesy or a trade. If it was a mistake, bill the client again.
- Rows from query 4: decide whether the client still owes it. If so, bill it again. If not, cancel or suspend the service.
- Rows from query 5: open the charge at the gateway and check for a dispute first. A lost chargeback does not show as a refund, and refunding or crediting it pays the client twice. No dispute: refund the client at the gateway or agree on a credit. WHMCS cannot refund a transaction from an invoice that is already Cancelled.
- Rows from query 6: open the invoice and compare the transactions with the balance before you change the status, then check that the service's next due date moved.

## Limits

Query 2 finds the notes by the text WHMCS writes on them, "Applied Credit Note", as seen on our two installs. A note created because someone cancelled one line of an invoice looks the same, so it is listed too when payments are below the total. Queries 2 and 3 leave out invoices with any refund. An invoice settled with the client's own credit is not listed. A payment someone booked on the wrong invoice shows up as missing here and as extra in [duplicate-payments](../duplicate-payments/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: the six cases above plus the ones that must not match, such as a note that only waives a late fee, a partial refund, a refund followed by a new payment, an invoice paid with credit and totals one cent off) and compares each query with `test/expected-N.tsv`.

## Related

- The client paid and WHMCS never booked it: [payment-not-recorded](../payment-not-recorded/)
- Checking whether the December 2026 WHMCS security flaw was used on you: [cve-2026-138269](../cve-2026-138269/)
- Refunded in full and the service still runs: [refunded-still-active](../refunded-still-active/)
- Affiliate commission kept on a refunded invoice: [affiliate-commissions](../affiliate-commissions/)
- Paid, but the late fee never came in, or open only because of it: [late-fees](../late-fees/)
- Paid invoices with no number, or a number used twice: [invoice-numbers](../invoice-numbers/)
- Paid through Mass Payment and an original stayed open, or was paid twice: [mass-payment](../mass-payment/)
- The same payment booked twice: [duplicate-payments](../duplicate-payments/)
- Open invoices the client's own credit already pays: [account-credit](../account-credit/)
- Paid, and the service never left Pending: [paid-but-pending](../paid-but-pending/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds and the amount per currency. It covers queries 1, 4, 5 and 6, not 2 and 3. It never changes a record.
- The same four checks with a link to each invoice and an e-mail when a new one appears: [Brasa Billing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
