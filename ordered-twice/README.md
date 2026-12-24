# WHMCS client ordered the same thing twice: two services, domains or add-ons billed for one site

A client who needs a bigger plan places a new order instead of an upgrade. Another one cannot find the invoice and orders again. WHMCS sees two separate services, so it renews and invoices both, each on its own date. No invoice is wrong, which is why a duplicate invoice check does not find it. These read-only queries look for the second copy.

| Query | What a row means |
|---|---|
| [1-same-plan-same-site.sql](1-same-plan-same-site.sql) | One client pays for the same product twice or more on the same domain. |
| [2-old-plan-still-billed.sql](2-old-plan-still-billed.sql) | One client pays for two different plans of the same `kind` on the same domain, such as Starter and Business. The old plan was probably never closed. |
| [3-two-clients-one-site.sql](3-two-clients-one-site.sql) | Two client accounts pay for a plan of the same `kind` on the same domain. The site changed hands, or the client signed up again. |
| [4-domain-listed-twice.sql](4-domain-listed-twice.sql) | The same domain name is on two live domain records and both renew. |
| [5-addon-twice-on-one-service.sql](5-addon-twice-on-one-service.sql) | The same add-on is billed twice on one service. |
| [6-pending-copy-with-open-invoice.sql](6-pending-copy-with-open-invoice.sql) | A second order is still Pending, with an open invoice, for something the client already has (`live_id`). |

`kind` is the server module, such as `cpanel`. For a product with no module it is the product group. Hosting next to e-mail or SEO on the same domain is normal and is not listed.

## Why it happens

- **Block Existing Domains is off.** The setting [stops a new product order](https://docs.whmcs.com/9-1/system/general-settings/general-settings-ordering/) for a domain that is already pending, active or suspended. It is under Configuration > System Settings > General Settings > Ordering.
- **It was turned off on purpose.** With it on, hosts reported that a client who [only registered the domain could not buy hosting for it](https://whmcs.community/topic/85161-fixed-not-able-to-buy-hosting-when-domain-already-registered/), and that a [domain could not be ordered again as a transfer](https://whmcs.community/topic/136185-duplicate-domain/) to another registrar.
- **The client ordered instead of paying.** In that second thread, the host thinks the client placed a new order rather than pay the open invoice, and the domain ended up listed twice.
- **Someone on your team added it.** One admin tested an order, deleted the invoices and [left the extra orders active](https://whmcs.community/topic/226777-manually-fixing-duplicate-orders-in-the-database/). Two months later the client's hosting was suspended for the unpaid one.

## What to do with a row

**Do not start with Terminate.** The WHMCS steps to [cancel a service immediately](https://docs.whmcs.com/9-1/products/service-tutorials/cancel-services-immediately/) say to click Terminate when the product has a module. If both services point to the same account on the server, that removes the site the client is still paying for.

1. Open both services and compare Server and Username. [wrong-server/6](../wrong-server/6-two-services-one-account.sql) lists the pairs that share an account.
2. Ask the client, or check your notes. Two plans on one domain can be a deal you made.
3. Keep the one that matches the real account and is paid. Close the other:
   - same account on the server: set its Status to Cancelled by hand and save;
   - its own account, and nothing in use on it: Terminate is safe.
4. Cancel any invoice still open for the closed one.
5. If the client paid for both, work out how many periods and decide on credit or a refund.

For the other rows:

- **Query 3**: find out who owns the site now, then close the service on the other account. To put both accounts together, read [before-merging-clients](../before-merging-clients/) first.
- **Query 4**: keep the record that has the registrar and the right expiry date. Set the other to Cancelled.
- **Query 5**: check that the client did not want two, such as two extra IPs, before you cancel one.
- **Query 6**: cancel the pending order and its invoice, unless the client wants a second one.

Next time a client needs a bigger plan, use [Upgrade/Downgrade](https://docs.whmcs.com/9-1/products/service-tutorials/upgrade-or-downgrade-a-service/) on the service. It bills the difference and leaves one service.

## Limits

- Only services with a domain are compared. VPS or licences sold without one are not checked.
- `www.example.com` and `example.com` count as one site. Other subdomains count as different sites.
- Free, one-time and 0.00 services are left out, because nobody is paying twice for them.
- Totals add up different billing cycles as they are. 10.00 monthly plus 100.00 annually shows as 110.00.
- Query 3 compares amounts as stored. The two clients may use different currencies.
- Query 6 only lists copies with an open invoice, and only when the first one is live. Two unpaid orders with nothing live yet are not listed.

## What it found on our own installs

- One of the two: a single client in query 2, with two paid cPanel plans on one domain since 2022, both on the same server account. We have not established whether that was agreed or forgotten, so we left it as it is.
- The other: nothing.
- Queries 1 and 3 to 6 returned nothing on either, so they have only seen synthetic rows. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh ordered-twice` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as a closed service, a free one, hosting next to a mailbox, a domain that was transferred away and a new order after the old service ended) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- One service, two invoices for the same period: [duplicate-invoices](../duplicate-invoices/)
- Upgrades that were paid and never applied: [upgrades-not-applied](../upgrades-not-applied/)
- One person on two client accounts: [duplicate-clients](../duplicate-clients/)
- Guide: [Why WHMCS billed the same service twice](https://www.designmastersolutions.com/whmcs-addons/whmcs-duplicate-invoices/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs billing checks inside the WHMCS admin and shows how many records each one finds.
- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) checks payments, invoices, credit and unbilled items, with a link to each record. The six queries here are not in it.
