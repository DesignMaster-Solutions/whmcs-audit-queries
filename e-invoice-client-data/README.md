# WHMCS e-invoicing: find the clients whose Tax ID or address an e-invoice cannot use

An e-invoice is a file another system reads, and it is refused when the buyer's data is wrong. A PDF never complained about an empty Tax ID or a VAT number with no country prefix. These read-only queries list the clients to fix before you send the first one.

| Query | What a row is |
|---|---|
| [1-no-usable-tax-id.sql](1-no-usable-tax-id.sql) | A company with Tax ID empty or unusable, or a client whose number was typed in a custom field, where e-invoicing does not look. |
| [2-vat-number-wrong-for-country.sql](2-vat-number-wrong-for-country.sql) | An EU or UK company whose Tax ID is not a VAT number of its country: no prefix, another country's number, or the wrong format. |
| [3-tax-exempt-with-no-tax-id.sql](3-tax-exempt-with-no-tax-id.sql) | A client marked Tax Exempt with no usable Tax ID, and how much you billed them without tax. |
| [4-address-incomplete.sql](4-address-incomplete.sql) | Name, street, city, postcode or country missing, or filled with something like `-` or `n/a`. |
| [5-billing-contact-on-invoices.sql](5-billing-contact-on-invoices.sql) | A Billing Contact that takes the Tax ID or the company name off the invoice, or changes the Tax ID or the country. |

All five look only at Active clients you billed in the last 13 months.

## Who has to send them, and when

These are the dates for invoices between businesses in the same country, read on official pages in December 2026. Ask your accountant which ones apply to you.

- **Germany:** paper and PDF are still allowed until December 31, 2026. In 2027 they are only allowed for sellers with up to €800,000 of turnover the year before, and that ends on December 31, 2027 ([§ 27 (38) UStG](https://www.gesetze-im-internet.de/ustg_1980/__27.html)).
- **France:** every business must be able to receive them since September 1, 2026. Large and mid-size companies send them since that day, small ones [from September 1, 2027](https://entreprendre.service-public.gouv.fr/actualites/A15683). The invoice must also show [the client's SIREN](https://www.service-public.gouv.fr/professionnels-entreprises/vosdroits/F31808).
- **Poland:** most businesses since April 1, 2026, the last ones [from January 1, 2027](https://ec.europa.eu/digital-building-blocks/sites/spaces/DIGITAL/pages/467108896/eInvoicing+in+Poland).

WHMCS has its own [E-Invoicing addon](https://docs.whmcs.com/9-1/addon-modules/e-invoicing/), in Peppol format. In December 2026 it is a limited release, by invitation, for installations in Belgium. Other connectors have to get the client from the same place, so the list is worth fixing whichever one you use.

## What gets refused

- **WHMCS** asks for name, country, currency and a Tax ID with [5 to 20 characters](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-addon-modules/e-invoicing/e-invoicing-client-data-errors/): letters, digits, spaces and `.` `/` `-`.
- **Peppol** wants the country code in front of the VAT number ([BR-CO-09](https://docs.peppol.eu/poacc/billing/3.0/rules/ubl-tc434/BR-CO-09/)) and the buyer's country ([BR-11](https://docs.peppol.eu/poacc/billing/3.0/rules/ubl-tc434/BR-11/)). With no tax on the invoice because of reverse charge, it wants the buyer's VAT or registration number ([BR-AE-02](https://docs.peppol.eu/poacc/billing/3.0/rules/ubl-tc434/BR-AE-02/)). For a sale to another EU country, it has to be the VAT number ([BR-IC-02](https://docs.peppol.eu/poacc/billing/3.0/rules/ubl-tc434/BR-IC-02/)).

## What to do with a row

- **Query 1, `custom_field` filled:** copy the number to the client's Tax ID field. If you once used the EU VAT addon, [Tax Configuration](https://docs.whmcs.com/9-1/payments/tax-configuration/) shows a **Custom Field Migration** that moves them all. If not, the [UpdateClient](https://developers.whmcs.com/api-reference/updateclient/) API call has a `tax_id` field.
- **Query 1, no custom field:** ask the client. Some small businesses have no VAT number, so an empty one can be right.
- **Query 2:** for `no prefix`, the row shows the number as it should be written. Ask the client about the other two, and check the answer on [VIES](https://ec.europa.eu/taxation_customs/vies/).
- **Query 3:** ask for the number, or turn Tax Exempt off if there is none. Show the ones with money in `billed_without_tax` to your accountant.
- **Query 4:** ask the client, or correct it in the Profile tab.
- **Query 5:** complete the contact, or set Billing Contact back to the default. WHMCS prints [the contact's details](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-invoices/unexpected-invoice-details/), not the profile's.

**Before you change many clients at once:** with VAT validation and automatic tax exemption on, saving a number that fails the check takes the exemption away. Try one client first. And if [Store Client Data Snapshot](https://docs.whmcs.com/9-1/billing-and-invoicing/invoicing-tutorials/snapshot-customer-invoice-data/) is on, invoices already issued keep the old data.

## Seen on our own installs

Two live installs on WHMCS 9.1.3. On the one in Brazil, every row of query 1 but one was a client whose number sits in a custom field, with Tax ID empty. On the one in the US, query 4 found one client with no street and no city. The other queries returned nothing, so queries 2, 3 and 5 were only seen finding something on synthetic data. We have no access to the WHMCS E-Invoicing addon, and none of this was run against it.

## Limits

- Query 2 checks how the number is written, against [the VIES table](https://ec.europa.eu/taxation_customs/vies/#/faq). It does not check that the number exists or belongs to that client.
- Query 2 only knows VAT numbers. A company that gave its national registration number, such as a French SIREN, is listed too.
- Query 1 finds a custom field by its name (VAT, Tax, NIF, CNPJ, SIREN and others). If yours has another name, add it to the list in the query.
- A company with no Company Name in WHMCS looks like a person. It is only listed if its number is in a custom field.
- Query 3 does not know why the client is exempt. A charity or a public body can be right with no number.

## Test

`../test.sh e-invoice-client-data` loads [test/fixture.sql](test/fixture.sql) (synthetic: a good and a bad number for each of the 28 countries, numbers with spaces and dots, a number of 4, 5, 20 and 21 characters, custom fields that only look like a tax number, contacts with the same number written another way, clients billed 13 months ago and one day earlier) and compares each query with `test/expected-N.sql`.

## Related

- Invoices going out with no tax at all: [tax-not-charged](../tax-not-charged/)
- The same Tax ID on two accounts: [duplicate-clients](../duplicate-clients/)
- The invoice never arrives because the address is mistyped: [client-email-typos](../client-email-typos/)
- Closing the year first: [year-end-accounting](../year-end-accounting/)
- Guide: [Find why WHMCS is not charging tax](https://www.designmastersolutions.com/whmcs-addons/whmcs-not-charging-tax/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Our addons do not check e-invoicing data. [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free) runs inside the WHMCS admin and counts the billing records that do not add up, such as payments booked twice.
