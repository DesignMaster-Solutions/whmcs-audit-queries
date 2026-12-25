# WHMCS not charging tax

The invoice still adds up and the client pays it, so a missing tax line goes unnoticed until the tax return is due. It nearly always comes from one of four places. These read-only queries read each one.

| Query | What a row means |
|---|---|
| [1-is-tax-switched-on.sql](1-is-tax-switched-on.sql) | Not a list of problems: the state of the switch. `TaxEnabled` must read `on`; off voids every rule and every Apply Tax box. `TaxDomains` decides whether domains are taxed. `Tax rules 0` with the switch on means nobody is taxed. |
| [2-rules-that-never-add-anything.sql](2-rules-that-never-add-anything.sql) | A rule at 0%, above 100% (1700 typed for 17), with no name, or with the country saved as a word (`Brazil`, `United States`) by an import or the API. WHMCS matches the client's 2-letter country code, so that rule never matches anyone. |
| [3-two-rules-for-the-same-place.sql](3-two-rules-for-the-same-place.sql) | Two rules on the same level for the same country and state, even written as `MA` and `ma `. WHMCS applies the first one it finds, so editing the other changes nothing. A level 2 rule stacks on level 1 and is not a duplicate. |
| [4-paid-items-with-apply-tax-off.sql](4-paid-items-with-apply-tax-off.sql) | Paid, visible products and add-ons with their own Apply Tax box off. A product copied from an untaxed one keeps it off. Free, hidden and retired items are left out, and the query returns nothing when you have no tax rule. |

## Seen on our own installs

On one of our two live WHMCS, Tax Support was on with no rule at all: query 1 reads `TaxEnabled on` and `Tax rules 0`, and queries 2 to 4 return nothing. Neither install collects tax, so that is correct there, but the switch tells the next person the opposite. If you do not charge tax, turn Tax Support off.

## Before you act

- Run on a copy of the database or with a read-only user.
- Fix it in the admin: Configuration > System Settings > Tax Configuration for the switch and the rules, and the Apply Tax box on each product and add-on.
- A fix only changes the next invoices, renewals included. Invoices already sent keep their amounts; correct them with a credit note or a new invoice, as your accountant prefers.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: one rule of each broken kind, a duplicate written in another case, plus the ones that must not match: a lower-case country code, an empty country, a level 2 rule, free, hidden and retired items) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- Tax exempt with no Tax ID, VAT numbers an e-invoice would refuse: [e-invoice-client-data](../e-invoice-client-data/)
- Open invoices still at the old tax rate, or with the wrong tax: [invoice-amount-wrong](../invoice-amount-wrong/)
- Step-by-step guide: [Find why WHMCS is not charging tax](https://www.designmastersolutions.com/whmcs-addons/whmcs-not-charging-tax/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- The same tax checks inside the WHMCS admin, run only when your store charges tax, with the rest of the catalog checks: [Brasa Pricing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace).
