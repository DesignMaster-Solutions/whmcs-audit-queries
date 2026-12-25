# WHMCS database too big: what fills it and what you can trim

The admin area got slow, the daily backup fails or the cron hangs on it, and the database is hundreds of megabytes for a few hundred clients. Most of that is logs. These read-only queries show which tables take the space, what keeps filling them, and which rows are old enough to go.

WHMCS says its own backup [usually starts to fail once the database passes 20 MB](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-the-database/large-database-backup-failures/). That is why query 1 uses 20 MB as its limit.

| Query | What a row means |
|---|---|
| [1-big-tables.sql](1-big-tables.sql) | A table that takes 20 MB or more on disk. Start here. `empty_mb` is space left by deleted rows. |
| [2-old-log-rows.sql](2-old-log-rows.sql) | A log that still holds rows more than a year old. |
| [3-cron-zero-counters.sql](3-cron-zero-counters.sql) | A cron counter that wrote 10,000 rows or more just to say 0. |
| [4-logging-left-on.sql](4-logging-left-on.sql) | Debug logging somebody turned on and never turned off. |
| [5-same-activity-line.sql](5-same-activity-line.sql) | One line written 500 times or more to the activity log in 30 days. |
| [6-file-that-keeps-failing.sql](6-file-that-keeps-failing.sql) | A file behind 500 or more rows of the error log. |
| [7-heavy-emails.sql](7-heavy-emails.sql) | Saved e-mails of 100 KB or more, by subject. |

## What to do, in this order

1. **Stop the source first.** Turn off what query 4 lists and fix what queries 5 and 6 point at. Otherwise the table is back in a few weeks.
2. **Take a backup** with [cPanel or mysqldump](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-the-database/large-database-backup-failures/). WHMCS warns that its support [cannot help with some cases once the logs are gone](https://docs.whmcs.com/9-1/system/system-cleanup/).
3. **Trim** with the table below.
4. **Give the space back**: **Utilities > System > Database Status > Optimise Tables**. Deleting rows alone does not shrink the file. The rebuild needs free disk space, so do it off-peak.

## Which tables you can trim

| Table | What it is | How to trim it |
|---|---|---|
| `tblmodulelog` | Module debug log. Only for troubleshooting. | **System Logs > Module Log**: turn logging off, then **Reset Module Debug Log**. WHMCS says to give its database user the [DROP privilege](https://docs.whmcs.com/9-1/troubleshooting/logs-in-whmcs/) while you use this screen. |
| `tbllog_register` | Cron history. See the next section. | No screen for it. |
| `tblemails` | A copy of every e-mail sent to clients. | [System Cleanup](https://docs.whmcs.com/9-1/system/system-cleanup/) > Advanced > **Prune Saved Emails**. It is also your proof that a notice went out, so keep what you may need in a dispute. [Disable Reply Email Logging](https://docs.whmcs.com/9-1/system/general-settings/general-settings-support/) stops saving ticket replies twice. |
| `tblactivitylog` | Activity log. | System Cleanup > Advanced > **Prune Client Activity Logs**. The [Limit Activity Log](https://docs.whmcs.com/9-1/system/general-settings/general-settings-general/) setting only covers system lines. Lines tied to a client stay until you prune them. |
| `tblgatewaylog` | What the payment gateways answered. | System Cleanup > Simple > **Empty Gateway Log**. It empties everything and touches no transaction. Run [payment-not-recorded](../payment-not-recorded/) first, because it reads this log. |
| `tblticketmaillog` | E-mails read by ticket import. | System Cleanup > Simple > **Empty Ticket Mail Import Log**. A refused e-mail exists only here: check [tickets-not-imported](../tickets-not-imported/) first. |
| `tblwhoislog` | Domains visitors searched for. | System Cleanup > Simple > **Empty Whois Lookup Log**. |
| `tblerrorlog` | PHP errors. | Fix the file in query 6. On both our installs this table stays near 10,000 rows. |
| `tbladminlog` | Admin logins. | Keep it. It is small, and [admin-access](../admin-access/) needs it. |
| `mod_...` | Belongs to an addon or module. | Ask its vendor. |
| Any other `tbl...` | Not in this list, so do not assume it is a log. | Leave it. Never delete from invoices, transactions, services or clients to save space. |

## tbllog_register, the one with no button

WHMCS describes this table as [the history behind the Automation Status page](https://requests.whmcs.com/idea/cleanup-tool-to-prune-tbllog_register-table), and the daily cron e-mail is built from it. Every cron run adds a row per counter, even when the count is 0. With the cron every 5 minutes, that is up to 288 rows a day for each one.

System Cleanup has no option for it. The request to add one is years old and has over 140 votes. In the forum, WHMCS staff [answered with a DELETE by date](https://whmcs.community/topic/294006-tbllog_register-is-huge/), after a backup. This version goes in blocks, because one huge DELETE [can fail on MySQL's lock limit](https://whmcs.community/topic/296879-tblmodulelog-too-large-to-work-with-in-phpmyadmin/):

```sql
-- This one deletes. Back up first, then repeat it until it reports 0 rows.
DELETE FROM tbllog_register WHERE created_at < NOW() - INTERVAL 90 DAY LIMIT 50000;
```

You lose the Automation Status history from before that date. Pick the number of days you want to keep.

## Seen on our own installs

Two live installs on WHMCS 9.1.3, with the cron every 5 minutes. All their logs together are small, so this is about the pattern, not the size.

- `tbllog_register` has about 365,000 rows on one and 342,000 on the other, for 11 months. On both, 92% are four counters that say 0: e-mails sent, e-mails failed, campaign e-mails queued and jobs executed.
- **Limit Activity Log** is 10,000 on both. They hold 10,024 and 10,018 system lines, and another 12,366 and 6,370 client lines on top.
- The error log was full of one of our own hook files, loaded twice: 8,540 of about 10,000 rows on one install. It pushed everything older than half a day out of the log.
- A gateway that is switched off but still called wrote over 4,400 copies of the same line on the other one. WHMCS explains [that message here](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-payments/gateway-module-activation-errors/).
- **Log Errors** was still on since 2019 on one. On the other it is off and the error log is just as full, so turning it off may not be enough.
- Whois searches go back to 2010.
- Query 7 came back empty on both, and `ModuleDebugMode` was never on. Those rows were only seen on synthetic data. We have not run the DELETE above on a live install.

## Limits

- Sizes in query 1 come from MySQL's own statistics. MySQL 8 can show them up to a day old. On a server with one shared InnoDB file, `empty_mb` shows the free space of the whole file for every table.
- Queries 2 and 5 count back from the last line of the activity log, not from today, so they work on an old copy.
- Query 5 compares the first 100 characters. Lines that start with a different client name or number count as different.
- On a table of several gigabytes, queries 2, 6 and 7 read every row. Use a copy.
- A small database can still be slow. [Optimize Performance](https://docs.whmcs.com/9-1/system/system-tutorials/optimize-performance/) covers the other causes.

## Test

`../test.sh database-too-big` loads [test/fixture.sql](test/fixture.sql) (synthetic: a 24 MB addon table, a half-empty module log, a row one second over a year old in every log, a counter with 9,999 zeros next to one with exactly 10,000, an e-mail one byte under 100 KB) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql), the same install after the clean-up, and expects no rows at all.

## Related

- The cron hangs or stopped: [cron-not-running](../cron-not-running/)
- E-mails in the log that never reached the client: [emails-not-sent](../emails-not-sent/)
- A removed gateway that something still calls: [old-payment-gateway](../old-payment-gateway/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Our addons do not check database size and only read your data. Each one creates a single small table for what you dismiss. [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free) looks for billing records that do not add up.
