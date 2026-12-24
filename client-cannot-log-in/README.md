# WHMCS client cannot log in, or the password reset never arrives

The client is sure the e-mail is right. You see the same address on the Profile tab. WHMCS still refuses the login, and the password reset does not arrive. Since WHMCS 8 the client account and the login (the user) are two records with two e-mail addresses, and the Profile tab only shows one of them. These read-only queries find the clients who are locked out, or will be the next time they try.

| Query | What a row means |
|---|---|
| [1-login-email-is-not-the-profile-email.sql](1-login-email-is-not-the-profile-email.sql) | The owner logs in with `login_email`, not with the address on the profile. If `other_user_id` is filled, the profile address belongs to another login. |
| [2-account-with-no-owner.sql](2-account-with-no-owner.sql) | No login owns this account. `other_logins` = 0 means nobody at all can open it. |
| [3-login-with-no-password.sql](3-login-with-no-password.sql) | The login exists and its password is empty. |
| [4-login-opens-no-account.sql](4-login-opens-no-account.sql) | The login works and is linked to no client, although its address is on a client's profile or contact. |
| [5-old-sub-account-with-no-login.sql](5-old-sub-account-with-no-login.sql) | A contact that could log in before WHMCS 8 and cannot open this client's account now. |
| [6-invitation-expired.sql](6-invitation-expired.sql) | Somebody was invited to the account, never accepted, and the link is dead. |
| [7-client-on-a-banned-ip.sql](7-client-on-a-banned-ip.sql) | A ban still running covers the address this client last logged in from. |

One client complaining? Open the client's **Users** tab and read the e-mail there. That is the address to log in with, and the one the password reset goes to.

## What to do with a row

Confirm who you are talking to before you change a login. "I lost access to my old e-mail, change it to this one" is also how accounts get stolen, so check through a phone number or address you already had on file.

1. **Query 1, `other_user_id` empty:** tell the client which address to use, or change it in Users > Manage User. [WHMCS does not sync the two](https://docs.whmcs.com/9-1/clients/client-management-tutorials/match-user-and-client-details/), so a change on the Profile tab never reaches the login. Different on purpose is fine too: a web designer can own the login while the invoices go to the customer.
2. **Query 1, `other_user_id` filled:** the profile address cannot be given to this login while the other one has it. Look at what the other login opens. If it is the same person, associate that user with this client and [make it the owner](https://docs.whmcs.com/9-1/clients/client-management-tutorials/add-and-associate-users/).
3. **Query 2:** Users > Associate User, then Manage User > Make Owner.
4. **Query 3:** use [Change Password](https://docs.whmcs.com/9-1/clients/client-management-tutorials/set-a-user-password-manually/) or Send Password Reset Email. Until then **Login as Owner** can answer ["Access Denied"](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-authentication/oops-access-denied-errors/) without naming a permission.
5. **Query 4:** associate the login with the client, after you check it should have access. Someone may have removed it on purpose.
6. **Query 5:** same as query 4 if `user_id` is filled. If it is empty, associate the contact's address as a new user.
7. **Query 6:** Users > Resend Invite, or Cancel Invite if nobody needs it. [Invitations last 7 days](https://docs.whmcs.com/9-1/clients/users-and-client-accounts/).
8. **Query 7:** delete the ban at [System Settings > Banned IPs](https://docs.whmcs.com/9-1/system/banned-ip-addresses/) if you know the client. A `*` that covers a whole mobile or office network locks out more people than the one you meant.

## Causes no query can see

- **Every client gets "Login Details Incorrect":** the address in the browser does not match the [WHMCS System URL](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-authentication/login-details-errors/), for example after a move or a new SSL certificate.
- **The link from your own site or app fails for one client:** [WHMCS denies single sign-on](https://docs.whmcs.com/9-1/troubleshooting/troubleshoot-authentication/sso-closed-user-errors/) when the client status is Closed.
- **The client lost the two-factor device:** turn it off in Users > Manage User.
- **The address is right and no e-mail arrives at all:** [emails-not-sent](../emails-not-sent/) and [client-email-typos](../client-email-typos/).

## Seen on our own installs

We ran the seven queries on two live installs on WHMCS 9.1.

- Query 1 found 68 clients on one install, out of 247 that are not closed, and 1 on the other. Most log in without trouble, 53 of the 68 within the last year. On three of them another login already uses the profile address. One of those three had a typo in the login only (`gmail.com.br`).
- Query 4 found two logins, both on that list of three.
- Query 5 found one contact whose login exists and is not linked to that client.
- Queries 2, 3, 6 and 7 came back empty on both, so those rows were only seen on synthetic data.

So a row in query 1 is not an error by itself. It is the answer to have ready when that client writes in.

## Limits

- Needs WHMCS 8 or newer. Older versions keep the password on the client.
- Query 5 trusts the old sub-account mark on the contact. A login you removed on purpose after the upgrade is listed too.
- Query 6 leaves out invitations that were accepted with a different address, and the cancelled ones.
- Query 7 only knows the last address each login used. A client at a new address is not listed.
- The queries never read a password. Query 3 only checks whether the field is empty.

## Test

`../test.sh client-cannot-log-in` loads [test/fixture.sql](test/fixture.sql) (synthetic: addresses that differ only in case or spaces, helpers next to owners, closed clients, an invitation sent again, expired and wildcard bans) and compares each query with its expected rows. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- The login or the profile has a misspelled address: [client-email-typos](../client-email-typos/)
- The client opened a second account because the first one did not open: [duplicate-clients](../duplicate-clients/), then [before-merging-clients](../before-merging-clients/)
- Who can log in to the admin area: [admin-access](../admin-access/)
- Guide: [Find the clients your invoices never reach](https://www.designmastersolutions.com/whmcs-addons/whmcs-client-email-typos/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- The second account, matched to the first inside the WHMCS admin, with what each one holds: [Brasa Duplicate Clients](https://marketplace.whmcs.com/product/9274-brasa-duplicate-clients?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). It never merges or edits a client, and it does not check logins.
