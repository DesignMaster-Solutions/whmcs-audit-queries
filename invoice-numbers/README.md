# WHMCS invoice numbers: duplicates and gaps

Two clients hold an invoice with the same number, or the accountant asks where invoice 1042 went. Many countries want invoice numbers that are unique and in sequence, and WHMCS keeps the counters as plain settings an admin can edit. These read-only queries list the repeats, the holes and the paid invoices with no number, and warn when the next number has been used before.

| Query | What a row means |
|---|---|
| [1-same-number-on-two-invoices.sql](1-same-number-on-two-invoices.sql) | One number carried by more than one invoice, with each invoice ID and its status. |
| [2-numbers-missing-from-the-sequence.sql](2-numbers-missing-from-the-sequence.sql) | A hole: `missing` numbers between `number_before` and `number_after` that no invoice carries, and the invoices on each side. |
| [3-paid-with-no-number.sql](3-paid-with-no-number.sql) | Sequential Paid Invoice Numbering is on, and this invoice was paid without getting a number. |
| [4-next-number-already-used.sql](4-next-number-already-used.sql) | The counter is at or below a number already in use. `first_repeat` is the first number that will come out twice. |
| [5-two-counters-one-format.sql](5-two-counters-one-format.sql) | Both numberings are on and print the same format, from two separate counters. |

All rows empty and you never set up numbering? Then your invoices only have the WHMCS invoice ID, and none of this applies.

## The two counters

Both are in [Tax Configuration](https://docs.whmcs.com/9-0/payments/tax-configuration/):

- **Custom Invoice Numbering** gives a number when the invoice is created. Unpaid and cancelled invoices use numbers too.
- **Sequential Paid Invoice Numbering** gives a number when the invoice is paid, and adds 1 for each payment.

## What to do with each result

- **Query 1**: do not renumber an invoice the client already has. Ask your accountant how to correct it, then fix the cause with queries 4 and 5. Two rows paid in the same second point to two payments handled at once, a case [reported on the WHMCS forum](https://whmcs.community/topic/298135-duplicate-invoicenumbers-when-using-sequential-paid-invoice-numbering-feature/).
- **Query 2**: a deleted invoice and a counter moved forward by hand both leave a hole. Look for the deletion in the activity log around the dates of the two invoices. Cancel invoices from now on instead of deleting them. If both numberings are on with different formats, holes in the custom series are expected when a paid invoice takes its paid number: check the paid series.
- **Query 3**: open the invoice and see how it was marked Paid. Ask your accountant before you give it a number late.
- **Query 4**: set Next Invoice Number (`custom`) or Next Paid Invoice Number (`paid`) to one more than `highest_used`. WHMCS says to only ever increase the custom one. If the counter restarts every month or year, put `{YEAR}` or `{MONTH}` in the format so the numbers do not come out the same.
- **Query 5**: give one of them its own format, such as `PRO-{NUMBER}` for invoices not paid yet.

## Seen on our own installs

All five return nothing on our two live installs, because neither uses custom or sequential numbering. The rows these queries return were only seen on synthetic data.

## Limits

- Query 2 reads the digits at the end of the number. With `{NUMBER}/{YEAR}` it returns nothing, and with `{YEAR}{NUMBER}` and no separator it reports holes that are not there.
- Query 2 does not see numbers lost at the end of a series, or between two series.
- Query 4 only checks the format in use today.
- Queries 1 and 2 cannot see an invoice that was deleted, only the hole it left.
- Credit note and debit note numbers have counters of their own and are not checked.
- Query 2 needs MySQL 8.0 or MariaDB 10.2 and later.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: a repeated number, holes in two series, a paid invoice with no number, two counters behind and sharing a format, plus cases that must not match) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and every query must return nothing.

## Related

- The same period billed twice, not the same number: [duplicate-invoices](../duplicate-invoices/)
- Invoices whose status does not match the money: [paid-without-payment](../paid-without-payment/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) flags the same number on two invoices inside the WHMCS admin, with a link to each one. [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free) counts them. Neither checks for holes or reads the counters, so keep queries 2 to 5 for that.
