# Who can log in to your WHMCS admin? Unused admins, no two-factor, old API keys

A WHMCS admin account reaches every client, every invoice and, depending on the role, the servers. After a security scare, or when someone leaves the team, these are the questions to answer: who can still get in, and did anyone get in who should not? These read-only queries answer from the admin list, the API credentials and the login logs.

If you came here because of the December 2026 security update, start with [cve-2026-138269](../cve-2026-138269/). That flaw is about invoices marked as paid. This folder checks the admin area, which the advisory does not mention.

| Query | What a row means |
|---|---|
| [1-admin-without-two-factor.sql](1-admin-without-two-factor.sql) | An enabled admin who logs in with only a password. |
| [2-admin-nobody-uses.sql](2-admin-nobody-uses.sql) | An enabled admin with no login in the last 90 days. |
| [3-api-credential-nobody-uses.sql](3-api-credential-nobody-uses.sql) | An API credential that still works and has not been used in the last 90 days. |
| [4-added-in-the-last-90-days.sql](4-added-in-the-last-90-days.sql) | An admin or API credential created in the last 90 days, including the ones already disabled or deleted. You should recognise every row. |
| [5-login-by-a-missing-admin.sql](5-login-by-a-missing-admin.sql) | A username that logged in to the admin area and has no account today: deleted or renamed. |
| [6-login-from-a-new-network.sql](6-login-from-a-new-network.sql) | An admin who logged in during the last 30 days from a network they had never used. |
| [7-repeated-failed-logins.sql](7-repeated-failed-logins.sql) | An IP address with 3 or more failed admin logins in 90 days. `then_logged_in` is who got in from that IP afterwards. |

## What to do with a row

1. **Ask before you act.** A new network is usually a trip or a new phone plan, and a missing admin is often a temporary account a developer or support removed.
2. **Query 1:** turn on [two-factor authentication](https://docs.whmcs.com/9-1/system/authentication/two-factor-authentication/) and [require it for admins](https://docs.whmcs.com/9-1/system/authentication/authentication-tutorials/require-2fa/). Each admin sets it up at the next login.
3. **Query 2:** disable the admin. That also stops their API credentials.
4. **Query 3:** find out what the key was for, then delete it under System Settings > Manage API Credentials. Changing the admin's password [does not stop the key](https://docs.whmcs.com/9-1/system/authentication/api-credentials/).
5. **Queries 4 to 7, and nobody can explain the row:** save the rows and the web server's access log first. Then disable the account, delete its API credentials and change the passwords of the other admins. Check what the account did in the Activity Log, and treat the server, registrar and gateway passwords stored in WHMCS as seen.

## Limits

- No row does not prove nobody got in. Someone with access to the database or the files does not need a login, and can delete these logs.
- An admin inserted straight into the database may have no creation date, so query 4 misses it. Read the full list too: `SELECT id, username, email, disabled FROM tbladmins;`
- Query 1 reads the setting WHMCS stores per admin. It does not see protection outside WHMCS, such as a password on the admin directory or an IP restriction.
- Query 2 calls an account unused when the admin log has no login. If your log was cleaned, it can list someone who does log in.
- Query 3 trusts the last access date WHMCS records. Turn the key off on a day you can watch the integration.
- Query 6 compares the first two parts of the address. An attacker on the same provider as the admin does not show up.
- Query 7 reads the Activity Log, which WHMCS trims to the size in General Settings (Limit Activity Log). Behind a proxy that is not set up as trusted, every login can show the proxy's IP.

## What it found on our own installs

On our two live installs, queries 2, 3, 4 and 7 returned nothing. We do not publish what query 1 said, and neither should you: that list helps an attacker. Query 5 found one login by a temporary account, from an IP address the owner had logged in from the same morning. Query 6 found one admin on a new network, which a colleague had been using for months. Neither was an intrusion. If a query lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh admin-access` loads [test/fixture.sql](test/fixture.sql) (synthetic: admins, keys and logins on both sides of each date limit, IPv4 and IPv6, and the ones that must not match) and compares each query with `test/expected-N.sql`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Signs that the December 2026 payment flaw was used on you: [cve-2026-138269](../cve-2026-138269/)
- Invoices marked Paid with no money behind them, by an admin or by anyone else: [paid-without-payment](../paid-without-payment/)
- Promo codes that make orders free: [free-promo-codes](../free-promo-codes/)
- Client accounts opened by bots or card testers: [fake-signups](../fake-signups/)
- Free, to see the billing side: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs billing checks inside the WHMCS admin and shows how many records each one finds. It does not check admin accounts or logins.
