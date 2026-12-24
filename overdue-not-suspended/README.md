# WHMCS did not suspend an overdue client: find out why

The client has not paid and the site is still online. WHMCS sends reminders, the cron runs, and the service stays Active. These read-only queries list every service in that state, one query per reason.

| Query | What a row means |
|---|---|
| [1-suspension-is-off.sql](1-suspension-is-off.sql) | Enable Suspension is off and the service is more than 7 days overdue. |
| [2-past-suspension-days.sql](2-past-suspension-days.sql) | Suspension is on, nothing protects the service, and it is still Active after Suspend Days. `last_error` is what the server module answered. |
| [3-override-with-no-end.sql](3-override-with-no-end.sql) | Override Auto-Suspend is ticked with no date, or a date more than 90 days away. Listed even while the client pays, because nothing will stop the service on the day they do not. |
| [4-extra-time-still-unpaid.sql](4-extra-time-still-unpaid.sql) | The client is past Suspend Days and online because someone gave them extra time. `do_not_suspend_until` is when it ends. |
| [5-unpaid-invoice-but-due-date-ahead.sql](5-unpaid-invoice-but-due-date-ahead.sql) | A renewal invoice is more than 7 days late, but the service's next due date is today or later. |
| [6-addon-overdue-service-running.sql](6-addon-overdue-service-running.sql) | The client pays for the service and stopped paying for an add-on on it. |

## How WHMCS decides

- The cron looks at the **next due date on the service**, [not at the invoice](https://docs.whmcs.com/9-1/billing-and-invoicing/billing-logic/). An unpaid invoice alone suspends nobody.
- It acts when Enable Suspension is on and the service is overdue by Suspend Days, both in [Automation Settings](https://docs.whmcs.com/9-1/system/automation/automation-settings/).
- [Override Auto-Suspend](https://docs.whmcs.com/9-1/clients/client-profile/products-services-tab/), on the client's Products/Services tab, makes it wait until a date. With `00/00/0000` the service is never suspended. The same box also holds back automatic termination.
- If the server module refuses, the service stays Active and the reason goes to the Activity Log.

## What to do with a row

Check first that the client did not pay some other way.

- **Query 1:** this may be your choice. Before you turn Enable Suspension on, go through the list: the next daily run can suspend all of them.
- **Query 2, with `last_error`:** fix what it says, then click Suspend under Module Commands. "Cannot perform action without accounts username" means the Username field on the service is empty: fill it in with the account's name on the server.
- **Query 2, with no error:** the cron has not tried, or the log was trimmed. Check that the suspension task runs: [cron-not-running](../cron-not-running/).
- **Query 3:** untick the box, or put a date on it. If it is a deliberate deal, write the reason in the service's notes.
- **Query 4:** nothing to fix. Note the date and follow up with the client before it.
- **Query 5:** open the invoice. If the client owes it, collect it or set the next due date back to the unpaid period, and the cron will act on it. Setting it back makes the service overdue at once. If the invoice is a leftover, cancel it.
- **Query 6:** `suspend_parent` = 0 means the add-on does not take the service down with it. Decide whether to collect, cancel the add-on, or tick Suspend Parent Product on it in the catalog.

## Seen on our own installs

Two live installs on WHMCS 9.1, both with automatic suspension on:

- Query 2 found one hosting account, 18 days overdue with Suspend Days at 7. The cron had tried on 11 days and got "Cannot perform action without accounts username" each time.
- Query 3 found one service with the override ticked and no date. The client is paid up, so nobody had a reason to look at it.
- Queries 1, 4, 5 and 6 found nothing on either, so their rows were only seen on synthetic data.

## Limits

- The queries read WHMCS, not your server. An account suspended directly in cPanel or Plesk still shows as Active here.
- `last_error` and `failures` need the English text WHMCS writes to the Activity Log, and only count what is still in the log.
- Query 2 waits one day past Suspend Days, in case today's cron has not run yet.
- Query 5 reads items of type Hosting. Late invoices for domains, add-ons and other items are not in it.
- Services in Pending are left out.

## Test

`../test.sh overdue-not-suspended` loads [test/fixture.sql](test/fixture.sql) (synthetic: services on both sides of every date limit, an override that ended yesterday, a date left behind with the box unticked, free and one-time items) and compares each query with `test/expected-N.sql`. Query 1 runs with suspension turned off by [test/before-1.sql](test/before-1.sql). Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- The due date is ahead because a period was skipped: [skipped-billing-periods](../skipped-billing-periods/)
- The opposite problem, clients suspended after they paid: [paid-but-suspended](../paid-but-suspended/)
- Suspended long ago and never removed from the server: [not-terminated](../not-terminated/)
- Old invoices nobody is going to pay: [unpaid-never-paid](../unpaid-never-paid/)
- Clients who asked to cancel and are still running: [cancellation-requests](../cancellation-requests/)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs billing checks inside the WHMCS admin and shows how many records each one finds.
- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists the overdue services the cron tried and failed to suspend, with a link to each one. It does not list overrides, so keep query 3 for those.
