# WHMCS usage nobody pays for: disk and bandwidth overages, metric billing, accounts left on the server

A client uses three times the disk of the plan and pays the same. You turned on Overages Billing or metric billing, and no usage line ever reaches an invoice. Or an account you cancelled a year ago is still on the server. WHMCS already stores what each account uses, so these read-only queries can show all three without touching the server.

| Query | What a row means |
|---|---|
| [1-over-the-limit-for-free.sql](1-over-the-limit-for-free.sql) | Over the plan's disk or bandwidth limit, on a product that charges for neither. |
| [2-over-the-soft-limit-not-charged.sql](2-over-the-soft-limit-not-charged.sql) | Overages Billing is on, the account is over the soft limit, and the client got no overage line for that domain in 45 days. |
| [3-overage-with-no-price.sql](3-overage-with-no-price.sql) | Overages Billing is on and the cost is 0.0000. |
| [4-usage-never-read.sql](4-usage-never-read.sql) | WHMCS reads this server, but not this service. No usage, nothing to bill. |
| [5-server-no-longer-read.sql](5-server-no-longer-read.sql) | A cPanel, Plesk or DirectAdmin server with active services and no reading in 3 days. |
| [6-usage-setting-turned-off.sql](6-usage-setting-turned-off.sql) | A global setting is off, and products need it to bill usage. |
| [7-metric-on-a-long-cycle.sql](7-metric-on-a-long-cycle.sql) | Metric billing on a service that does not renew monthly. The usage waits for the renewal, or never comes on a free or one-time service. |
| [8-account-on-server-with-no-service.sql](8-account-on-server-with-no-service.sql) | The account is on the server and no open service has that domain. `closed_service_id` filled means you cancelled it in WHMCS and it is still hosted. |

## Two different features

WHMCS can bill usage in two ways, and each has its own switches.

- **[Overages Billing](https://docs.whmcs.com/9-1/billing-and-invoicing/overage-billing/)** is on the product's Other tab: a soft limit and a cost per unit for disk and bandwidth. WHMCS calculates it on the last day of the month. Queries 2 and 3.
- **[Usage Billing](https://docs.whmcs.com/9-1/products/configuration-options/usage-billing/)**, or metric billing, is on the Module Settings tab: a price per metric (disk, bandwidth, mailboxes, sub-accounts). WHMCS adds it to the renewal invoice. Query 7.

## What to do with a row

1. **Query 1:** offer the next plan up, or price the extra usage. Tell clients before you start to charge for something that was free.
2. **Query 2:** before the last day of the month this is a preview, not an error. After it, check that the daily cron ran that day ([cron-not-running](../cron-not-running/)). A soft limit of 0 [bills all usage from the first unit](https://help.whmcs.com/a/1145802-troubleshooting-unexpected-overage-invoices), so make sure a 0 is what you want before you fix anything.
3. **Query 3:** set the cost. If you only charge for one of the two, WHMCS says to give the other [a very high soft limit](https://docs.whmcs.com/9-1/billing-and-invoicing/overage-billing/) such as 999999999. Those are not listed.
4. **Query 4:** an empty `username` is the first thing to fix. If it is filled, check that the account still exists on the server under that name.
5. **Query 5:** use Test Connection in System Settings > Servers. A dead server can also [stop the whole daily cron](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-cron-issues/cron-metrics-polling-timeout/) while WHMCS waits for it.
6. **Query 6:** `UpdateStatsAuto` is [Update Usage Statistics](https://docs.whmcs.com/9-1/system/automation/automation-settings/) in Automation Settings. `MetricUsageInvoicing` is [Enable Metric Usage Invoicing](https://docs.whmcs.com/9-1/system/general-settings/general-settings-invoices/) in General Settings > Invoices.
7. **Query 7:** WHMCS recommends the monthly cycle for these products.
8. **Query 8:** look at `closed_service_id` first. Ask why it is still there: the site may be yours, or kept as a favor. If not, bill it again or remove it. **Terminating deletes the files**, so take a backup first. `open_elsewhere` filled usually means a migration left the old copy behind.

## Seen on our own installs

We ran the eight queries on two live installs on WHMCS 9.1, both on cPanel.

- Query 8 found seven accounts on each. On one install, four of the seven belong to services cancelled in WHMCS, two of them due since 2023. The other ten never had a service: our own apps, previews and test accounts.
- Query 4 found two active services with an empty username.
- The other six came back empty, because neither install bills overages or metrics. No account was over its limit either: cPanel stops an account at its quota, so expect query 1 to matter more where the quota is soft or unlimited on the server. Those rows were only seen on synthetic data.

## Limits

- Query 8 reads the list the Tenant Usage Metrics task stores, twice a day, for cPanel, Plesk and DirectAdmin. It matches on the main domain, so a changed main domain and a reseller's own customers are listed too. For a server that is no longer read it shows the last list, so check `last_seen`.
- Queries 1 and 2 use the last reading. WHMCS keeps one, not a history.
- Query 2 does not know about a [Disk Space or Bandwidth option](https://docs.whmcs.com/9-1/billing-and-invoicing/overage-billing/) that raises the limit of one service. It also looks for the word "Overage", so with invoices in another language it lists charged clients too.
- Neither of our installs has metric billing on, so we have not seen queries 1, 6 and 7 read a real metric setting. If a metric is on in your product and query 6 or 7 ignores it, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).
- Whether a metric has a price is not checked. Open the product's Module Settings tab for that.
- Add-ons with metrics are not covered, only products.

## Test

`../test.sh usage-not-billed` loads [test/fixture.sql](test/fixture.sql) (synthetic: accounts exactly at the limit, limits in MB, GB and TB, metrics turned off or deleted, a line on another client's invoice, a service ordered today) and compares each query with its expected rows. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Overdue accounts WHMCS should have removed: [not-terminated](../not-terminated/)
- Services WHMCS never invoices at all: [unbilled-services](../unbilled-services/)
- Services on no server or the wrong one: [wrong-server](../wrong-server/)
- Extra disk sold as an option and not billed: [configurable-options](../configurable-options/)
- Guide: [Find services WHMCS never bills](https://www.designmastersolutions.com/whmcs-addons/find-unbilled-services/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists services, add-ons and domains WHMCS never bills, inside the WHMCS admin. It does not check usage, so keep these queries for that.
