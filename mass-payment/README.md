# WHMCS mass payment: leftover invoices, originals still unpaid, paid twice

Mass Payment lets a client pay several invoices at once. To do it, WHMCS creates one more invoice whose lines are the other invoices ("Invoice #101", "Invoice #102"). When that one is paid, WHMCS turns the money into credit and [applies it to each original](https://docs.whmcs.com/9-1/billing-and-invoicing/invoicing-tutorials/create-a-mass-payment-invoice/). When it is not paid, it stays there. These read-only queries find what goes wrong around that extra invoice.

| Query | What a row means |
|---|---|
| [1-original-paid-mass-still-open.sql](1-original-paid-mass-still-open.sql) | The mass payment invoice is open and an original on it is already paid, cancelled, refunded or deleted. `still_owed` is the part that is still due; 0.00 means none of it. |
| [2-one-invoice-on-several-open.sql](2-one-invoice-on-several-open.sql) | An open invoice sits on two or more open mass payment invoices. |
| [3-mass-paid-original-still-open.sql](3-mass-paid-original-still-open.sql) | The client paid the mass payment invoice and this original is still open. `owes_now` is what WHMCS still wants for it. |
| [4-original-paid-twice.sql](4-original-paid-twice.sql) | An invoice paid directly and through a mass payment, or through two of them. `extra` is how much more than its worth is booked. |
| [5-mass-credit-not-applied.sql](5-mass-credit-not-applied.sql) | A mass payment gave the client credit for an invoice and the credit never went onto it. |
| [6-amount-out-of-date.sql](6-amount-out-of-date.sql) | The open mass payment invoice asks for a different amount than the original owes now. |

## Why it happens

- **The client left the checkout.** The extra invoice is created before the payment. Go back and press the button again, and there is another one. A host counted [five after five tries](https://whmcs.community/topic/159813-mass-payment-problem/); paying one left four open.
- **The client paid the originals one by one.** Nothing closes the mass payment invoice. On the forum the advice was to [cancel it by hand](https://whmcs.community/topic/232401-why-is-mass-payment-of-invoices-such-a-mess/).
- **You see it and the client does not.** WHMCS keeps these invoices out of the client area and out of the balance due. They are in your invoice list like any other, so someone on your team may mark one Paid to clear it. That books the money a second time.
- **A late fee came in between.** A WHMCS 9.0 user [reported](https://whmcs.community/topic/356504-critical-financial-report-issues-after-updating-to-whmcs-900/) that Mass Payment charged the original amounts without the late fees. The invoices stayed open for the fee and a service was suspended. We have not reproduced it.
- **The payment stopped halfway.** The credit goes to the originals one at a time, so an error in the middle can leave the rest unpaid.

## What to do with a row

- **Query 1, `still_owed` 0.00**: cancel the mass payment invoice. Do not mark it Paid.
- **Query 1, something still owed**: cancel it too. The client can pay the open original directly or start a new mass payment.
- **Query 2**: check that no payment is on its way for any of them, keep the newest and cancel the others.
- **Query 3**: if `owes_now` equals `paid_for_it`, look for the money in the client's credit (query 5) and apply it to the invoice. If only a late fee is left, decide whether you still want it: see [late-fees](../late-fees/).
- **Query 4**: open the gateway and count the charges. Two real charges: refund one or leave it as credit, and tell the client. One charge: the second transaction was typed in by someone, and your income is overstated by `extra`.
- **Query 5**: open the invoice and use Apply Credit. If it is Paid already, the client paid twice and the credit is theirs.
- **Query 6**: cancel the mass payment invoice before the client pays the wrong amount.

If you do not want these invoices at all, turn off Enable Mass Payment in Configuration > System Settings > General Settings > Invoices. [Merging](https://docs.whmcs.com/9-1/billing-and-invoicing/invoicing-tutorials/merge-invoices/) is a different thing: it moves the lines onto one invoice and deletes the others.

## Limits

- Query 4 leaves out a mass payment invoice with any refund on it, because that is usually the fix. If the refund was for something else, a double payment can be missed.
- Query 4 does not count client credit used on the original before the mass payment, so it can miss a case but not invent one.
- Query 5 reads the text WHMCS writes in the credit log. If someone removed that credit by hand and the client has other credit, the row is still listed.
- We have only seen mass payments made on WHMCS 8 and older. The WHMCS 9 side (credit and late fees as notes in `tblaccounts`) follows how our two installs, both on 9.1, book other invoices.

## What it found on our own installs

Two live installs, 16 mass payment invoices between them, all Paid.

- Query 4 lists two invoices on one install, both on the same mass payment invoice from 2020. The client had paid them by card, 16.45 and 19.75. Six minutes later the leftover for 36.20 was marked paid by hand, with no transaction ID. Stripe has two charges that day, not three. The income for that day is counted twice, and nobody noticed for six years.
- The other five queries returned nothing on both, so they have only seen synthetic rows. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh mass-payment` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as a cancelled leftover, a part payment finished by a mass payment, a double payment already refunded, and WHMCS 9 credit and late fee notes) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- The same payment booked twice, without a mass payment: [duplicate-payments](../duplicate-payments/)
- Overdue while the client has credit: [account-credit](../account-credit/)
- Marked Paid with no money behind it: [paid-without-payment](../paid-without-payment/)
- Old open invoices nobody will pay: [unpaid-never-paid](../unpaid-never-paid/)
- Guide: [Find duplicate payments in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-duplicate-payments/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs billing checks inside the WHMCS admin and shows how many records each one finds.
- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) checks payments, invoices, credit and unbilled items, with a link to each record. The six queries here are not in it.
