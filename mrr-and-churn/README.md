# WHMCS MRR and churn: monthly recurring revenue in SQL

How much comes in every month, and how many clients did you lose in March? WHMCS has no report for either. These read-only queries answer both, then list the records that make the answer wrong.

| Query | What it returns |
|---|---|
| [1-mrr.sql](1-mrr.sql) | Your monthly recurring revenue today, per currency: services, add-ons and domains. A yearly 120.00 counts as 10.00. |
| [2-churn-by-month.sql](2-churn-by-month.sql) | The last 12 full months: services running at the start, started, lost, churn in %, and the same in money. |
| [3-closed-with-no-date.sql](3-closed-with-no-date.sql) | Closed services and add-ons with no termination date. Query 2 can only guess the month they were lost. |
| [4-counted-but-not-coming.sql](4-counted-but-not-coming.sql) | Active items inside the total of query 1 that will probably not pay: the client asked to cancel, or an invoice is 30 days late. |
| [5-one-client-too-big.sql](5-one-client-too-big.sql) | Clients who bring 10% or more of the recurring revenue in their currency. |

Queries 1 and 2 are the report. In queries 3, 4 and 5, a row is something to look at.

## What the WHMCS reports show instead

- **[Income Forecast](https://docs.whmcs.com/9-1/system/reports/)** says how much is due in each coming month if every Active service and domain renews. It leaves out add-ons and billable items. A yearly plan shows up whole in its renewal month. In the 9.1.3 report file, domains set not to renew are still counted.
- **[Customer Retention Time](https://docs.whmcs.com/9-1/system/reports/)** gives the average life of a service, not how many you lost and when. In the 9.1.3 report file, a closed service with no termination date is counted up to its next due date. Query 2 does the same, and tells you how many in `lost_no_date`.

## How churn is counted

- A service is lost in the month it **ended**, not the month it was ordered. Queries that group closed services by `regdate` put a January order cancelled in March under January, which is [where this forum topic got stuck](https://whmcs.community/topic/301350-calculating-churn-rate/).
- `churn_pct` = lost in the month / running on the first day of the month.
- `at_start` + `started` - `lost` = `at_start` of the next month. If it does not add up in your copy, open an issue.
- **An order cancelled before the first payment is not churn.** Its next due date never moved past the registration date, so queries 2 and 3 leave it out. On our two installs that was 11 of the 41 closed services with a price, and not one of the 11 has a paid invoice. Counted as churn, they turned a month with no losses into one with three.
- Suspended services still count as running in query 2, and do not count in the total of query 1.
- WHMCS keeps only the last price of each service, so older months use that price.

## What to do with a row

- **Query 3:** find the real month (`last_paid`, or the client's Log tab) and fill in **Termination Date** on the client's [Products/Services tab](https://docs.whmcs.com/9-1/clients/client-profile/products-services-tab/). From now on, close services with the **Terminate** command when they have a module. It also removes the account from the server, so check that first.
- **Query 4:** subtract these from query 1 before you plan with the number. For the ones that asked to cancel, see [cancellation-requests](../cancellation-requests/). For the late ones, see [overdue-not-suspended](../overdue-not-suspended/).
- **Query 5:** nothing to fix in WHMCS. Know who they are, and check that their card and contact data are good.

## Seen on our own installs

Two live installs on WHMCS 9.1.3. Query 3 found 4 rows on one and 3 on the other. Query 4 found one service on one of them, with a cancellation request the total was still counting. Query 5 found one client on one of them. Late invoices in query 4 were only seen on synthetic data.

## Limits

- One total per currency. Nothing is converted.
- Query 2 covers services only. WHMCS stores no termination date for a domain, so domains are not in query 3 either.
- An upgrade changes the price without closing the service, so query 2 does not show upgrades or downgrades.
- Discounts that WHMCS adds as a separate invoice line, such as client group discounts, are not in the recurring amount and not taken off here.
- A service moved to another client keeps its dates, so it is neither lost nor started.

## Test

`../test.sh mrr-and-churn` loads [test/fixture.sql](test/fixture.sql) (synthetic: every billing cycle, a service that ended on the first day of the oldest month and one on the last day of the newest, one that came and left in the same month, orders never paid, a client with every billing cycle and exactly 10% next to one a cent short, a currency with 19 clients) and compares each query with `test/expected-N`.

## Related

- What clients owed you on December 31, and revenue paid in advance: [year-end-accounting](../year-end-accounting/)
- Active, and never invoiced: [unbilled-services](../unbilled-services/)
- Still paying the old price: [old-price-clients](../old-price-clients/)
- Discounts that never ended: [discount-not-ended](../discount-not-ended/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Our addons do not report MRR or churn. [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free) runs inside the WHMCS admin and counts the billing records that do not add up, such as active services WHMCS never invoices.
