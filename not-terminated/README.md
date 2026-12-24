# WHMCS services never terminated: overdue accounts still on your server

The client stopped paying months ago. WHMCS suspended the account, and it is still there, using disk and maybe a paid license. Or WHMCS says Terminated and the account never left the server. These read-only queries list both.

| Query | What a row means |
|---|---|
| [1-termination-keeps-failing.sql](1-termination-keeps-failing.sql) | Overdue, still open, and the last termination was refused. `last_error` is the reason. |
| [2-past-termination-days.sql](2-past-termination-days.sql) | Automatic termination is on, the item is past Termination Days, and it is still Active or Suspended. |
| [3-suspended-and-termination-is-off.sql](3-suspended-and-termination-is-off.sql) | Enable Termination is off and the service has been unpaid for more than 60 days. |
| [4-closed-after-a-failed-termination.sql](4-closed-after-a-failed-termination.sql) | Cancelled or Terminated in WHMCS, but the last termination failed. The account may still be on the server. |
| [5-fixed-term-is-over.sql](5-fixed-term-is-over.sql) | The product ends after a fixed number of days, usually a free trial, and this service is past them. |

## How WHMCS terminates

- [Automation Settings](https://docs.whmcs.com/9-0/system/automation/automation-settings/) has two fields: Enable Termination, and Termination Days, the days between the service becoming overdue and its removal from the server. The daily cron does it.
- A product can also end after a fixed term: Auto Terminate/Fixed Term, in the product's Pricing tab.
- Each result goes to the [Activity Log](https://docs.whmcs.com/8-13/troubleshooting/troubleshoot-products-and-services/unexpected-service-terminations/), for example `Module Terminate Failed - Service ID: 12 - Error: ...`. When it fails, the status does not change and the cron tries again the next day.

## What to do with each result

**Termination deletes the account and its files.** Take a backup, and check that the client did not pay some other way, before you terminate anything from this list.

- **Query 1**: read `last_error`. If the account no longer exists on the server, set the status to Terminated in WHMCS. If it is a login or connection error, fix the server's credentials and the next cron run should do the rest. "An unknown error occurred" was, for [one user on the forum](https://whmcs.community/topic/251989-auto-terminate-works-in-cpanelwhm-but-shows-error-in-whmcs/), PHP running out of memory: the accounts were gone from cPanel and still Suspended in WHMCS until they raised the limit from 64M to 128M.
- **Query 2**: look at `service_status` first. `deleted` means the add-on outlived its service: set the add-on to Cancelled. `suspension_override` = 1 means someone ticked the override on that service. If neither explains it, check that the Overdue Terminations task runs ([cron-not-running](../cron-not-running/)).
- **Query 3**: this is a choice, not an error. **Do not just turn Enable Termination on:** the next daily run would start deleting every account past Termination Days. Go through this list first.
- **Query 4**: look for the account on the server. An error such as "user does not exist" means it was already gone.
- **Query 5**: end the trial or move the client to a paid product.

## Seen on our own installs

Two live installs, both on WHMCS 9.1:

- One add-on had been overdue since 2021. Its module refused the termination ("Order has already expired.") and WHMCS tried again every day: 262 failures in the ten months of log we had. We closed it by hand in November 2026, so it is now in query 4.
- Query 2 found four add-ons on the other install, still Active and overdue since 2016 to 2018. The services they belonged to had been deleted.
- Query 4 also found one hosting account whose error was that the user did not exist: nothing left to remove.
- Queries 1, 3 and 5 found nothing on either, so their rows were only seen on synthetic data. Both installs have automatic termination on, and neither sells a fixed-term product.

## Limits

- Queries 1 and 4 read the Activity Log. If your log is pruned, older failures are gone. They also need the English text shown above; our installs run in Portuguese and English and both store it in English.
- No query connects to your server. For cPanel, Plesk and DirectAdmin, WHMCS stores the list of accounts it finds there: [usage-not-billed, query 8](../usage-not-billed/8-account-on-server-with-no-service.sql) compares it with your services.
- An account terminated directly in cPanel or Plesk does not change anything in WHMCS and only shows up here once it is overdue.
- We did not test whether the suspension override also stops the termination.
- Query 5 counts from the registration date.
- A client who asked to cancel and is still running is in [cancellation-requests](../cancellation-requests/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: each case above plus cases that must not match, such as a client who paid after a failure, a service one day short of the limit, free and one-time items) and compares each query with its expected rows. Query 3 runs with Enable Termination turned off by [test/before-3.sql](test/before-3.sql). Then it applies [test/healthy.sql](test/healthy.sql) and every query must return nothing.

## Related

- Overdue and never even suspended: [overdue-not-suspended](../overdue-not-suspended/)
- Overdue services the cron could not suspend: [paid-but-suspended](../paid-but-suspended/)
- Two services on one account, to check before you terminate either: [wrong-server](../wrong-server/)
- Add-ons whose service was deleted and that WHMCS never bills: [unbilled-services](../unbilled-services/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- [Brasa Billing Audit](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) lists overdue services the cron could not suspend and items WHMCS never bills, inside the WHMCS admin. It has no check for failed terminations, so keep these queries for those.
