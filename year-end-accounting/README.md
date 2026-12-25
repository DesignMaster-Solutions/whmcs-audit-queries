# WHMCS year-end accounting: receivables, client credit and deferred revenue on December 31

Your accountant asks what clients owed you on December 31. On January 10 it is too late to look: some of those invoices have been paid since, and WHMCS shows them as they are now. These read-only queries go back to the last day of last month and rebuild the numbers.

| Query | What it returns |
|---|---|
| [1-owed-on-closing-day.sql](1-owed-on-closing-day.sql) | Accounts receivable: every invoice open that day, what was owed on it, how late it was, and what happened to it since. |
| [2-receivables-month-by-month.sql](2-receivables-month-by-month.sql) | The rollforward of the last 12 full months: opening balance, invoiced, paid, refunded, credit used, written off, closing balance. |
| [3-client-credit-on-closing-day.sql](3-client-credit-on-closing-day.sql) | The credit balance each client had that day. It is money you owe them. |
| [4-paid-in-advance.sql](4-paid-in-advance.sql) | Deferred revenue: services, add-ons and domains already paid whose period runs past that day, and how much of each is still to earn. |
| [5-dates-to-fix-first.sql](5-dates-to-fix-first.sql) | Invoices whose dates put money in the wrong month in queries 1 and 2. |

Queries 1 to 4 are the report. In query 5, a row is something to look at before you send it.

## When to run it

Any day in January gives you December 31, and the 12 rows of query 2 are the whole year. For another day, replace `LAST_DAY(CURDATE() - INTERVAL 1 MONTH)` in queries 1, 3 and 4 with your own, for example `CAST('2026-12-31' AS DATE)`. Query 2 always shows the last 12 full months.

**Two checks that it adds up:** `currency_total` in query 1 is the last `closing` in query 2, and in each row of query 2 `opening + invoiced + added - paid + refunded - credit_used - written_off = closing`. If either fails in your copy, open an issue.

## What the WHMCS reports show instead

WHMCS has [no report](https://docs.whmcs.com/9-1/system/reports/) for deferred revenue or for a balance that rolls from month to month. There is an open [feature request](https://requests.whmcs.com/idea/accounts-receivable-rollforward) for the second one. The three closest reports, read in the 9.1.3 files:

- **Aging Invoices** only knows today. It leaves out invoices not due yet and every status other than Unpaid. An invoice exactly 30, 60, 90 or 120 days late falls in two of its periods and is added twice to the total. Its "120 +" line does not take off partial payments.
- **Credits Reviewer** lists the credits you gave between two dates, not the balance each client had.
- **Annual Income Report** adds up transactions by the month the money came in. A yearly plan paid in December is all December there.

## How the numbers are counted

- An invoice is open from its invoice date until the day it was paid or cancelled. One paid on January 5 is in query 1 for December 31, with `since_then` = `paid 2027-01-05`.
- `written_off` = cancelled invoices, credit notes, and invoices marked Paid with no payment. For the last kind, see [paid-without-payment](../paid-without-payment/).
- `added` = late fees, and money paid above the invoice that went to the client's credit.
- WHMCS 8 takes used credit off the invoice total and WHMCS 9 books it as a [credit note](https://docs.whmcs.com/9-1/billing-and-invoicing/credit-and-debit-notes/). The queries read both.
- [Mass Payment](../mass-payment/) and Add Funds invoices are left out: the first repeats other invoices, the second is not a sale. An invoice paid through a Mass Payment shows as `credit_used`, because that is how WHMCS pays it.
- Query 4 uses the period WHMCS printed on the invoice line, such as `(01/07/2026 - 30/06/2027)`, split by days, after the promo discount and before tax.

## What to do with a row of query 5

- **No date paid:** the [UpdateInvoice](https://developers.whmcs.com/api-reference/updateinvoice/) API call has a `datepaid` field. Until it is filled, queries 1 and 2 take the invoice as paid on the day it was issued.
- **No date cancelled:** UpdateInvoice has no field for it. The client's Log tab may say when it was cancelled. If it was after the closing day, add that invoice to query 1 by hand.
- **Last payment in another month:** usually a payment recorded a day or two off. Check the bank or the gateway, then correct the wrong one. [UpdateTransaction](https://developers.whmcs.com/api-reference/updatetransaction/) changes the date of a transaction.

## Seen on our own installs

Two live installs on WHMCS 9.1.3, one on MariaDB 10.11 and one on MySQL 9.7. Queries 1 and 2 gave the same total to the cent on both, for two different closing days. Query 5 found four rows on one and three on the other: six cancelled invoices with no cancel date, and one payment dated the day after the month ended. None of the invoices had tax included in the price, so that part of query 4 was only seen on synthetic data.

## Limits

- One total per currency. Nothing is converted.
- An invoice you deleted left no trace, so it is missing from past months too.
- A refund of an invoice that was already paid is not a receivable. It is not in `refunded`, which only shows money returned while the invoice was still open.
- Query 4 leaves out setup fees, upgrades, client group discounts, partial refunds, and lines with no period on them. WHMCS prints none on a domain transfer.
- Query 4 reads the printed period with the date format you use today. If you changed [Date Format](https://docs.whmcs.com/9-1/system/general-settings/general-settings-localisation/) since an invoice was issued, check its dates.
- This is what the database says, not accounting advice. Your accountant decides what to book.

## Test

`../test.sh year-end-accounting` loads [test/fixture.sql](test/fixture.sql) (synthetic: invoices paid or cancelled on the closing day and the day after, partial and reversed payments, credit used before and after, the credit and debit notes of WHMCS 9, exactly 30, 60 and 90 days late, two currencies, a two-year domain, prices with tax included) and compares each query with `test/expected-N.sql`.

## Related

- How much comes in every month, and how much you lose: [mrr-and-churn](../mrr-and-churn/)
- Open invoices nobody will pay: [unpaid-never-paid](../unpaid-never-paid/)
- Credit with no money behind it: [account-credit](../account-credit/)
- E-invoices from January on: [e-invoice-client-data](../e-invoice-client-data/)
- Tax missing from the invoices: [tax-not-charged](../tax-not-charged/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Our addons do not make accounting reports. [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free) runs inside the WHMCS admin and counts the billing records that do not add up, such as payments booked twice.
