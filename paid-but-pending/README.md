# WHMCS orders paid but still Pending

The client paid, the invoice says Paid, and the service, add-on or domain never left Pending. WHMCS does not put these in one list: a failed setup is a line in the Activity Log, and an order waiting for approval looks the same whether it was paid or not. These read-only queries list what was paid for and not delivered, and the error behind it.

| Query | What a row means |
|---|---|
| [1-service-paid-still-pending.sql](1-service-paid-still-pending.sql) | A service with a paid invoice, still Pending a day later. `setup_rule` says why it waits (see below). |
| [2-addon-paid-still-pending.sql](2-addon-paid-still-pending.sql) | The same for add-ons such as SSL, backup or an extra IP. Easy to miss, because the service it belongs to can be Active. |
| [3-domain-paid-still-pending.sql](3-domain-paid-still-pending.sql) | A domain the client paid to register or transfer that is not Active. `Pending` was never sent to the registrar; `Pending Registration` was sent and not confirmed. `Pending Transfer` shows up only after 7 days. |
| [4-setup-failed-still-pending.sql](4-setup-failed-still-pending.sql) | The latest `Module Create Failed` or `Domain Registration Failed` of the last 60 days for each service or domain still Pending, with the error text. Paid or not. |

Free items (a 0.00 invoice line), refunded invoices and orders nobody paid are left out of queries 1 to 3 on purpose.

## Reading `setup_rule`

It is the product's setting under Module Settings > Automation Settings:

| Value | Setting | What to do |
|---|---|---|
| `payment` or `order` | Set up automatically on first payment, or when the order is placed | WHMCS should have created it. Look for the error in query 4. |
| `on` | Set up when you accept the pending order | Nobody accepted it. Review the order and accept it with Run Module Create ticked. |
| empty | Do not set up automatically | Set it up by hand, or change the setting if you expected it to be automatic. |

For add-ons, `NULL` means a custom add-on typed on the service, with no predefined add-on behind it.

## Before you act

- Run on a copy of the database or with a read-only user.
- Check the server or registrar first. If the account or the domain already exists there and only WHMCS says Pending, change the status in WHMCS; running Create or Register again fails or makes a second one.
- Service: fix the cause in the error, then click Create under Module Commands on the service.
- Domain: do these first. Until it is registered, someone else can take the name. Common causes are a missing contact field, no balance at the registrar and Auto Registration off for that extension.
- Cannot deliver it? Refund through the invoice in WHMCS, so the transaction log stays right.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: the stuck cases plus the ones that must not match, such as a payment from today, a free item, a refunded invoice, a five-day-old transfer, and a service and an add-on that share the same ID) and compares each query with `test/expected-N.sql`. The dates are relative to today, so the expected rows are SQL too.

## Related

- Active, paid and the SSL certificate never came out: [ssl-not-issued](../ssl-not-issued/)
- Clients suspended after they paid: [paid-but-suspended](../paid-but-suspended/)
- Upgrades paid and never applied: [upgrades-not-applied](../upgrades-not-applied/)
- Services with no server, and plans whose next order has nowhere to go: [wrong-server](../wrong-server/)
- Renewals paid and never done at the registrar: [domain-not-renewed](../domain-not-renewed/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these four queries.
