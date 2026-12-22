# WHMCS free domains still renewing at 0.00

A domain bundled free with hosting renews at 0.00. That is right while the plan is active and still qualifies. When the client cancels, changes the billing cycle or moves to another product, the domain can stay at 0.00: either you pay the registrar every year for nothing, or WHMCS skips the renewal and the client's domain expires. These read-only queries find those domains and show which of the two will happen.

| Query | What a row means |
|---|---|
| [1-renewing-free-with-no-plan.sql](1-renewing-free-with-no-plan.sql) | An active domain at 0.00 that no active plan of the same client gives free: no service on that name, a cancelled one, a product without Free Domain or with it free only the first year, or a billing cycle or extension outside the offer. `price_today` is what the renewal would cost the client (NULL = that extension or term has no row in Domain Pricing). |
| [2-every-free-domain-next-to-its-plan.sql](2-every-free-domain-next-to-its-plan.sql) | Not a list of problems: every 0.00 domain beside its services and the product's Free Domain settings, healthy ones included. Read it to see why a domain from query 1 lost its cover. |
| [3-settings-that-decide-the-renewal.sql](3-settings-that-decide-the-renewal.sql) | Not a list of problems: the settings that decide what WHMCS does with a 0.00 domain when it is due. |

## Which of the two will happen

Read `active_services` from query 1 with `FreeDomainAutoRenewRequiresProduct` from query 3 (Auto Renew Requires Product, in General Settings > Domains):

- **`on` and `active_services` is 0**: WHMCS does not renew the domain automatically. It can expire while the client believes it is covered.
- **`on` and `active_services` is 1 or more**, or the setting is off: the domain renews and nobody is billed. You pay the registrar.

## Seen on our own installs

On our US install 13 active domains renew at 0.00. Eleven belong to a plan that covers them. Query 1 returns the other two, one of each kind: a client on a product that never had Free Domain, and a domain with no service at all. On our Brazilian install it returns nothing.

## Before you act

- Run on a copy of the database or with a read-only user.
- A domain you gave away on purpose shows up too. Leave it, or mark it Do Not Renew if you will not pay for it again.
- To start billing one, open it in the client's Domains tab, set Recurring Amount to the renewal price and save. Tell the client first: the next invoice will be new to them. Changing Domain Pricing alone does not reach domains already registered.
- Domains at 0.00 because of a promo code are in [free-promo-codes](../free-promo-codes/), and extensions priced at 0.00 for everyone are in [domain-renewal-price](../domain-renewal-price/). Both are left out of query 1.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: one domain for each way to lose the cover, plus the ones that must not match: covered plans, one written with other capitals and spaces, a client group price, a free extension, a promo code, Do Not Renew, a paid and a cancelled domain) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- Step-by-step guide: [Find the free domains WHMCS renews for nothing](https://www.designmastersolutions.com/whmcs-addons/whmcs-free-domain-renewals/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Domains renewed for money, paid and never done at the registrar: [domain-not-renewed](../domain-not-renewed/)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs the billing checks inside the WHMCS admin and shows how many records each one finds and the amount per currency. It never changes a record.
- Query 1 as a check inside the WHMCS admin, with a link to each domain and an e-mail when a new one appears: [Brasa Billing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
