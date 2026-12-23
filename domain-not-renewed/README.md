# WHMCS domain not renewed after the client paid

The renewal invoice says Paid, and the domain still expires. WHMCS moves the next due date when the invoice is paid, then asks the registrar to renew. If the registrar says no (no balance, a timeout, no registrar set on the domain), the invoice stays Paid and the due date stays a year ahead, so nothing in the invoice list looks wrong. These read-only queries compare what was paid with the expiry date.

| Query | What a row means |
|---|---|
| [1-renewal-paid-expiry-did-not-move.sql](1-renewal-paid-expiry-did-not-move.sql) | A domain with a renewal paid more than a day ago and the old expiry date still on it. `renewals_paid` counts the paid renewals that never happened. Status `Expired` means the client paid and may have lost the name anyway. |
| [2-renewal-failed-at-the-registrar.sql](2-renewal-failed-at-the-registrar.sql) | The latest `Domain Renewal Failed` of the last 60 days for each domain whose expiry date has not moved since, with the registrar's error. Paid or not, free domains included. |
| [3-expires-before-the-next-invoice.sql](3-expires-before-the-next-invoice.sql) | A live domain that expires more than 60 days before its next due date, so WHMCS will not invoice or renew it in time. A domain from query 1 can show up here too; the others usually had the due date moved by hand. |

All three sort by expiry date, the most urgent first. Free renewals (a 0.00 line), refunded invoices and domains transferred away are left out of query 1. Domains with no expiry date filled in are left out of all three, because there is nothing to compare: run a domain sync first.

## Seen on our own installs

- Query 1 found two domains on our US install: renewal paid by card, status Expired, and both names no longer exist in the .com registry. Nobody had noticed. It returned nothing on the Brazilian one.
- Query 2 returned nothing on either. The Activity Log there had 12 older renewal failures (no balance at the registrar, a timeout, an order the registrar held for processing) and every one of those domains did get its new expiry date later, which is why the query looks at the date and not only at the error.
- Query 3 found four domains on the Brazilian install. For all four, the public registry confirmed the expiry date in WHMCS, so the next due date was the wrong one.

## Before you act

- Run on a copy of the database or with a read-only user.
- Look the domain up in WHOIS or at the registrar first. If it is already renewed there, only the date in WHMCS is old: correct the expiry date or let the domain sync do it. Renewing again pays for a second year.
- Not renewed? Fix the cause in the error (usually the registrar balance), then click **Renew** under Registrar Commands on the client's Domains tab. The failed action may also be waiting in Utilities > Module Queue, where you can retry it.
- `registrar` empty: WHMCS has nobody to send the renewal to. Renew it where the domain really is, then set the registrar on the domain or keep a reminder for next year.
- Expired already: ask the registrar whether it is still in the grace or redemption period and what the restore costs. If the name is gone, refund through the invoice in WHMCS.
- Many rows at once: check **Auto Renew on Payment** in the Domains tab of Configuration > System Settings > General Settings. With it off, every paid renewal waits for you to click Renew.
- Rows from query 3: set the next due date back in line with the expiry date, so the next invoice goes out before the domain lapses.

## Limits

Query 1 compares the expiry date with the due date on the paid invoice line. A renewal invoiced more than 300 days before the domain expires is not caught until later. The expiry date in WHMCS is only as good as the last domain sync, so a row is a lead to check at the registrar, not a verdict.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: the stuck cases plus the ones that must not match, such as a payment from today, a renewal the registrar finished later, last year's renewal of a client who left, a refunded invoice, a domain set to Do Not Renew and a service that shares the domain's ID) and compares each query with `test/expected-N.sql`. The dates are relative to today, so the expected rows are SQL too.

## Related

- The same for SSL, backup and other add-ons, renewal paid and refused by the module: [ssl-not-issued](../ssl-not-issued/)
- New domains paid for and never registered: [paid-but-pending](../paid-but-pending/)
- Free domains that expire because WHMCS skips the renewal: [free-domain-renewals](../free-domain-renewals/)
- Domains renewing at an old price: [domain-renewal-price](../domain-renewal-price/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these three queries.
