# WHMCS cron not running or not finishing

No invoices went out, nobody was reminded, cards were not charged and nothing was suspended: when everything stops at once, look at the cron before the invoices. These read-only queries tell the four usual cases apart: the server stopped calling `cron.php`, it is called but the daily run never starts, the daily run starts and dies, or one task is stuck while the rest work.

| Query | What a row means |
|---|---|
| [1-cron-stopped.sql](1-cron-stopped.sql) | WHMCS logged activity more than two hours after the last cron call. `hours_silent` empty = no cron call was ever recorded. |
| [2-daily-run-skipped.sql](2-daily-run-skipped.sql) | The cron is called, but the daily run has not started for over 26 hours. `daily_hour` is the hour WHMCS waits for. |
| [3-daily-run-did-not-finish.sql](3-daily-run-did-not-finish.sql) | A daily run that started and never logged that it completed. `last_line` is the last thing it wrote. |
| [4-days-without-a-daily-run.sql](4-days-without-a-daily-run.sql) | A past gap: `days_missed` days with no daily run between two that did start. |
| [5-tasks-left-behind.sql](5-tasks-left-behind.sql) | One automation task over a day late while others kept running. `in_progress` 1 = WHMCS still has it marked as running. |

No rows from any of them means the cron is fine, and the missing invoice has its own cause: see [unbilled-services](../unbilled-services/).

## What to do with each result

- **Query 1**: check the cron entry on the server. WHMCS [recommends every 5 minutes and needs at least one call an hour](https://docs.whmcs.com/9-0/troubleshooting/troubleshoot-cron-issues/cron-frequency-warnings/). After a server move or a PHP upgrade, check that the path to `cron.php` and to the PHP binary still exist. If the entry is right and the row stays, compare the time zone PHP uses on the web and on the command line.
- **Query 2**: the cron has to run at least once [during the hour set in Automation Settings](https://docs.whmcs.com/9-0/troubleshooting/troubleshoot-cron-issues/cron-time-of-day-issues/). `*/5 * * * *` always does.
- **Query 3**: run the cron by hand with full output to see the error. The steps are in [Cron Failures](https://docs.whmcs.com/9-0/troubleshooting/troubleshoot-cron-issues/cron-failures/). `-F` repeats the daily tasks, so WHMCS says not to do it more than once in 24 hours. Memory limit, time limit and a hosting server that does not answer are common causes.
- **Query 4**: look at what should have happened on those days. [unbilled-services](../unbilled-services/) lists what was never invoiced and [card-not-charged](../card-not-charged/) the overdue invoices a saved card could have paid.
- **Query 5**: a single task left behind usually means that task fails every time. Run the cron by hand as in query 3 and look for its name. If nearly every daily task is listed, the problem is the daily run: go back to queries 2 and 3.

## Seen on our own installs

All five return nothing on our two live installs (WHMCS 9.1.2), where the cron runs every 5 minutes and the daily run finishes in under three minutes. The rows these queries return were only seen on synthetic data.

## Limits

- Queries 3 and 4 read the activity log, and WHMCS trims it. On our installs the cron lines go back about four weeks, not 90 days.
- Query 1 needs something in the activity log after the cron died, such as an admin or client login. Just log in to the admin first.
- Queries 1 and 2 compare times WHMCS wrote itself, so they are right on a copy of the database too. They show the state at the moment of the copy.
- They cannot see why the server did not call `cron.php`. That is in the server's own cron log.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: a silent cron, a skipped daily run, runs that died, missed days, a stuck task, plus cases that must not match) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql), a working install at the edge of each limit, and every query must return nothing.

## Related

- It stopped after an update to WHMCS 9: [before-upgrading-to-9](../before-upgrading-to-9/)
- The cron hangs on the backup, or its history table is huge: [database-too-big](../database-too-big/)
- The daily run started twice on the same day: [duplicate-invoices](../duplicate-invoices/)
- The cron runs but clients get no invoice e-mail: [emails-not-sent](../emails-not-sent/)
- Late invoices that never got a late fee: [late-fees](../late-fees/)
- Overdue accounts never removed from the server: [not-terminated](../not-terminated/)
- Services the cron could not suspend: [paid-but-suspended](../paid-but-suspended/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Our addons do not check the cron itself. After an outage, [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free) counts what the missed days left behind, such as active services with no invoice, and [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists each one.
