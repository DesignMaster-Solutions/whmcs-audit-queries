# WHMCS services on no server, the wrong server or a shared account

WHMCS can only create, suspend or terminate an account if it knows which server the account is on. After a migration, an import or a deleted server group, some services lose that link and nothing in the client list shows it. These read-only queries find them, the plans whose next order has nowhere to go, and the services that share one account.

| Query | What a row means |
|---|---|
| [1-no-server-on-the-service.sql](1-no-server-on-the-service.sql) | A live service whose module works on a server, with Server set to None or to a server that no longer exists. Rows with an empty `username` come first: the account was probably never created. |
| [2-server-of-another-module.sql](2-server-of-another-module.sql) | The product uses one module and the service sits on a server of another, such as a cPanel plan on a Plesk server. |
| [3-disabled-server-still-in-use.sql](3-disabled-server-still-in-use.sql) | A server you disabled in WHMCS still has live services on it. |
| [4-next-order-has-no-server.sql](4-next-order-has-no-server.sql) | A product you still sell has no enabled server for its next order. `problem` says why. `hidden` = 1 means it is not on the order form, but a direct link still works. |
| [5-server-is-full.sql](5-server-is-full.sql) | A server reached its Maximum No. of Accounts. `other_servers` = 0 means there is no other enabled server of that module. |
| [6-two-services-one-account.sql](6-two-services-one-account.sql) | Two live services have the same username on the same server. **Check these before you suspend or terminate either one.** |

## Why it happens

- **No default server.** Without a server group on the product, WHMCS uses the module's default server, the one with an [asterisk in the server list](https://docs.whmcs.com/9-1/servers/servers/). If no server has it, new orders can [stay in Pending](https://whmcs.community/topic/253433-whmcs-not-automating-server-creation/).
- **The group is empty or gone.** A product keeps the ID of its server group after the group is deleted.
- **The maximum is not a hard limit.** It decides when a group moves to the next server. With only one server, WHMCS [keeps creating accounts on it](https://whmcs.community/topic/229397-maximum-no-of-accounts/).
- **Accounts were imported twice**, or a second product was sold on top of an account that already existed.

## What to do with a row

- **Queries 1 and 2**: find the account on your servers first. If it exists, open the service in WHMCS, choose the right Server, check Username and save. That changes only the WHMCS record. If it does not exist, choose the server and click Create under Module Commands.
- **Query 3**: move the services to the server they live on now, or enable the server again.
- **Query 4**: on the product's Module Settings tab choose a group that has a server, or mark a default server for the module. If you no longer sell the product, tick Retired.
- **Query 5**: add a server to the group, or raise the maximum if the machine has room.
- **Query 6**: decide which service owns the account. If the client really bought two things on one account, keep the username on the hosting service and move the other to a product with no module. If one is a leftover, set its status to Cancelled by hand. Do not click Terminate on it.

## Limits

- No query connects to your servers. They only compare what WHMCS has stored.
- Query 1 skips modules that have no server in your list, such as licence or download modules, unless the service points to a deleted server.
- Query 5 counts services that are Active or Suspended in WHMCS. Accounts created directly on the server are not counted.
- Query 6 looks at the username only. Some modules store something else there, such as an e-mail address, and then two rows can be normal.
- Add-ons with their own server are not checked.

## What it found on our own installs

- One of the two: a free cPanel service with no server and no username (query 1), a hidden product whose server group was deleted (query 4), and one client with two paid services on the same cPanel account (query 6). If either of those two were suspended for a late invoice, the site behind both could go down.
- The other: nothing.
- Queries 2, 3 and 5 found nothing on either, so they have only been seen finding rows on the synthetic data. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh wrong-server` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as a closed service, a product with no module, a retired product and the same username on two different servers) and compares each query with `test/expected-N`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Two paid plans on one domain, whatever the server: [ordered-twice](../ordered-twice/)
- Orders that were paid and never set up: [paid-but-pending](../paid-but-pending/)
- Terminations the server refused: [not-terminated](../not-terminated/)
- Guide: [Find clients who paid and are still suspended](https://www.designmastersolutions.com/whmcs-addons/find-paid-but-suspended/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the billing side: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these six queries.
