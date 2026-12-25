# WHMCS 8.13 or 9.0 end of support: what to check before you update to 9.1

WHMCS stops supporting 9.0 on **December 31, 2026** and 8.13 on **January 31, 2027** ([dates](https://docs.whmcs.com/releases/updating-through-eol-versions/), which WHMCS calls anticipated). After that a version gets [no further releases, regardless of the reason](https://docs.whmcs.com/about-whmcs/whmcs-development/), security fixes included. These read-only queries list what in your database can break on the way to 9.1.

| Query | What a row is |
|---|---|
| [1-version-out-of-support.sql](1-version-out-of-support.sql) | Your version, if its support ended or ends within 90 days. |
| [2-php-not-ready.sql](2-php-not-ready.sql) | The cron runs on a PHP version that WHMCS 9 does not accept, or on 8.4 before WHMCS 9.1. |
| [3-modules-removed-or-changed.sql](3-modules-removed-or-changed.sql) | An active module that WHMCS removed, or that needs something new from you, and how many records use it. |
| [4-code-whmcs-does-not-ship.sql](4-code-whmcs-does-not-ship.sql) | Every active module, theme and order form that does not come with WHMCS: the list of vendors to ask. |
| [5-email-templates-with-removed-tags.sql](5-email-templates-with-removed-tags.sql) | An e-mail template with a Smarty tag that WHMCS 9.0 removed, such as `{php}`. |
| [6-google-mailboxes.sql](6-google-mailboxes.sql) | A support department that imports mail from Google, which only works with OAuth2 since 9.0. |

## The order that works

1. **Copy the whole installation to a test site** and update that one first. WHMCS [recommends it](https://docs.whmcs.com/8-13/system/updates/update-tutorials/prepare-to-update-whmcs/), and gives a free development license to those who buy from it directly.
2. **ionCube Loader 15.0.0**, before anything else. WHMCS says you [will have serious problems](https://docs.whmcs.com/releases/9-1/9-1-release-notes/) if you update to 9.1 without it. No query can see it: look at Utilities > System > PHP Info.
3. **PHP 8.2 or 8.3**, for the website and for the cron. WHMCS 8.13 [runs on both](https://docs.whmcs.com/8-13/installation-guide/system-requirements/), so you can change PHP before WHMCS. Leave 8.4 for after 9.1. From 8.12 or older you may have to stop at a version in between: WHMCS lists [what each one needs](https://docs.whmcs.com/releases/updating-through-eol-versions/).
4. **The vendors in query 4**: ask for a version that runs on WHMCS 9.1 and on that PHP.
5. **On 8.12 or older:** remove PayPal Basic and PayPal Checkout first, or the admin area answers with [an HTTP 500 error](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-updates/legacy-paypal-module-errors/). From 8.13 on this does not happen.
6. Back up the files and the database, then update.

## What to do with a row

- **Query 3, removed module:** move the clients before the update. The update [keeps the files of a removed module you still use](https://docs.whmcs.com/9-1/system/updates/legacy-module-removal/), so it can look fine for a while, but nobody maintains it any more. For PayPal, see who is still on it: [old-payment-gateway](../old-payment-gateway/).
- **Query 3, new setting:** fill it in right after the update. Without it, payments can arrive and not be recorded: [payment-not-recorded](../payment-not-recorded/) finds those.
- **Query 4, theme or order form:** a customised one is [a common cause of trouble after an update](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-updates/feature-issues-after-update/). On the test site, place an order and pay an invoice with it.
- **Query 5:** take the tag out. If the e-mail needs a calculated value, WHMCS shows how to [send it from a hook](https://docs.whmcs.com/8-13/customization/replace-legacy-smarty-tags/).
- **Query 6:** set up [OAuth2 for importing](https://docs.whmcs.com/9-1/support/support-tutorials/set-up-email-importing-google/). If WHMCS also sends through Google, do [the same for sending](https://docs.whmcs.com/9-1/system/email/email-tutorials/use-google-for-system-mail/). That setting is encrypted, so no query can show it.

## The day after

- **The cron stopped.** WHMCS 9 answers [403](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-cron-issues/cron-http-access-denied-errors/) when it is called by URL. Run it from the command line, or put the caller's IP address on the allowlist in the Security settings. Check with [cron-not-running](../cron-not-running/).
- **An invoice cannot be edited.** Issued invoices are locked since 9.0. In 9.1 there is [a setting for it](https://docs.whmcs.com/9-1/billing-and-invoicing/invoicing-tutorials/configure-invoice-immutability/).
- **An admin sees "You cannot use that password".** See [password rejected](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-authentication/password-rejected-errors/).
- **Compare billing.** Run [start-here.sql](../start-here.sql) on a copy before the update and again a week later. A number that jumped shows where to look.

## Seen on our own installs

Two live installs, already on WHMCS 9.1.3 with the cron on PHP 8.3. Query 4 listed our own theme, order form and modules on both, and one third-party addon on one of them. The other five returned nothing there, so they were only seen finding rows on synthetic data.

## Limits

- The dates and the module lists were read on December 25, 2026, on the WHMCS documentation and in the folders of WHMCS 9.1.3. WHMCS can change the dates.
- Query 2 sees the PHP of the cron. The website can run on another one.
- Query 4 goes by name. A changed copy of a module or theme that kept the original name is not listed, and neither are files in `includes/hooks` and fraud modules.
- Query 5 reads e-mail templates only. For the theme files, use Configuration > System Health, which scans them since WHMCS 8.7.
- WHMCS Cloud is updated by WHMCS. This is for installations on your own server.

## Test

`../test.sh before-upgrading-to-9` loads [test/fixture.sql](test/fixture.sql) (synthetic: 19 WHMCS versions from 7.10 to 10.0, PHP from 7.4 to 8.10, each removed module, every module that comes with 9.1.3, an addon turned off, a hidden product group, text that only looks like a removed tag) and compares each query with `test/expected-N`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- The December 2026 security fix, if you are not updating yet: [cve-2026-138269](../cve-2026-138269/)
- Clients on PayPal Basic or Checkout, and gateways you already removed: [old-payment-gateway](../old-payment-gateway/)
- Client e-mails that never became a ticket: [tickets-not-imported](../tickets-not-imported/)
- Guide: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Our addons do not check whether you can update. [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) (free) runs inside the WHMCS admin and counts the billing records that do not add up, so you can compare before and after.
