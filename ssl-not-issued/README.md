# WHMCS SSL certificate paid but not issued

The client pays for an SSL certificate, the invoice says Paid, the service says Active, and the certificate never comes out. WHMCS keeps the certificate order in its own table (`tblsslorders`), and billing does not look at it, so the renewal invoice goes out every year anyway. These read-only queries put the two side by side. The last one does the same for any module renewal, backup and e-mail add-ons included.

| Query | What a row means |
|---|---|
| [1-paid-not-issued.sql](1-paid-not-issued.sql) | Active and paid, but the latest SSL order is not Completed. `ssl_status` tells you whose turn it is. |
| [2-paid-no-ssl-order.sql](2-paid-no-ssl-order.sql) | Active and paid, with no SSL order at all. Nothing was sent to the provider. |
| [3-closed-but-order-open.sql](3-closed-but-order-open.sql) | The service or add-on was closed or deleted and its SSL order is still open. |
| [4-issued-but-not-on-the-site.sql](4-issued-but-not-on-the-site.sql) | The certificate was issued, but the site had no valid one, or a free one, the last time WHMCS looked. |
| [5-renewal-paid-module-failed.sql](5-renewal-paid-module-failed.sql) | The client paid the renewal of a service or add-on and the module refused it. `paid_since` is what came in from the first failure on. |

## Why it happens

- **The client never finished the order.** Unless the certificate is an add-on on a cPanel, Plesk or DirectAdmin account, the client gets an e-mail with a link and has to [send a CSR and pick an approver address](https://docs.whmcs.com/9-1/marketconnect/service-providers/ssl-certificates/). Until then the order says Awaiting Configuration.
- **Validation stopped halfway.** The approval e-mail went to a mailbox nobody reads, or the site was not reachable for the file check.
- **It was sold as a product, not as an add-on.** WHMCS [installs a certificate by itself](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-marketconnect/ssl-certificates/ssl-provisioning-issues/) only when the order is an add-on of the hosting service.
- **An order that never validated cannot be renewed.** DigiCert changed this in 2022, and WHMCS answers ["This certificate cannot be renewed. Please place a new order."](https://marketplace.whmcs.com/help/connect/kb/digicert_ssl_certificates/troubleshooting/this_certificate_cannot_be_renewed_error) The client's invoice is already paid by then.
- **A failed renewal is one line in the Activity Log.** The service stays Active and the next invoice goes out on time.
- **Closing the service may not close the order.** A host [reported it in 2011](https://whmcs.community/topic/158637-canceldelete-ssl-order/): the configuration link still worked after the refund.

## What to do with a row

- **Query 1**: open the service and click Check Status first, because the certificate may be out already. Awaiting Configuration: click Resend Configuration Email, or Configure Certificate if you have the CSR. Waiting for validation: check the approver address with the client. Cancelled or Expired: place a new order, or stop billing for it.
- **Query 2**: run Module Create on the service or add-on and see what the module answers.
- **Query 3**: click Cancel on the SSL order, or ask the provider to, before you count the service as closed.
- **Query 4**: click Install Certificate, or send the client the certificate. If the site is happy on a free one, tell the client before the next renewal. They are paying for something they do not use.
- **Query 5**: read `last_error`. "This order has expired" means a new order, not another try. Then decide with the client what to do about the periods in `paid_since`.

## Limits

- `ssl_status` can be behind. On our install WHMCS had e-mailed "Your SSL certificate is now ready for installation" for four orders that still said Awaiting Issuance weeks later.
- A certificate paid today can be in query 1 for a good reason. Company validation (OV and EV) takes days.
- Query 2 learns which products are SSL from the orders you already have. If a product never created an SSL order for anyone, it is not checked.
- Query 4 checks the domain on the service. A certificate bought for a subdomain is not seen, and behind Cloudflare the visitor gets Cloudflare's certificate even when yours is on the server.
- Query 5 sees only what the Activity Log still holds. WHMCS trims it to the size in General Settings.
- SSL modules that keep orders in their own tables are not covered by queries 1 to 4.

## What it found on our own installs

- Query 3 lists four orders on one install, all Awaiting Issuance on add-ons we had closed the day before.
- With closed items counted as active, query 1 lists the same four. Three of them had been paid since 2019. Query 4 lists one more, a paid certificate on a site that runs on Let's Encrypt.
- Counted the same way, query 5 lists four backup add-ons. Their renewals failed 13 times in 2026 and every invoice was paid. The first failure was in February and we only noticed in November.
- The other install sells no SSL and returned nothing. Query 2 has only seen synthetic data. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh ssl-not-issued` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as an order replaced by a completed one, an unpaid invoice, a check that failed once and passed later, and a renewal that went through on the second try) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Paid and still Pending: [paid-but-pending](../paid-but-pending/)
- Domain renewal paid and not done: [domain-not-renewed](../domain-not-renewed/)
- Add-on still billed on a cancelled service: [cancellation-requests](../cancellation-requests/)
- Guide: [Find services suspended after the client paid](https://www.designmastersolutions.com/whmcs-addons/find-paid-but-suspended/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Inside the WHMCS admin: [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) checks payments, invoices, credit and unbilled items, with a link to each record. The five queries here are not in it.
