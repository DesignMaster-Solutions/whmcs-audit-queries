# WHMCS not charging the saved card

The client has always paid by card, and this time nothing was charged. The invoice just sits there Unpaid until the service is suspended. Most of the time WHMCS had no card to try: it [deletes expired cards on the 1st of the month](https://docs.whmcs.com/9-0/system/automation/automation-settings/) unless you tell it not to. These read-only queries list the clients it cannot charge, most of them before the renewal is due.

| Query | What a row means |
|---|---|
| [1-no-card-to-charge.sql](1-no-card-to-charge.sql) | A client with something that renews on a card gateway and no saved card that gateway can charge. `last_card_removed` is when their last card was deleted (empty = no deleted card on record). `cards_on_other_gateways` above 0 means the card was saved on another gateway, usually the one you used before a switch. |
| [2-card-expires-before-the-renewal.sql](2-card-expires-before-the-renewal.sql) | A client whose saved cards will all be expired by the time something renews in the next 60 days. `first_due` is the first renewal no card reaches. |
| [3-auto-charge-turned-off.sql](3-auto-charge-turned-off.sql) | A client with **Disable CC Processing** ticked in their profile, so the cron skips them even with a card saved. |
| [4-overdue-with-a-card-on-file.sql](4-overdue-with-a-card-on-file.sql) | An overdue invoice whose client has a saved card that has not expired, or a saved bank account. `last_attempt` shows when WHMCS last tried it: a date means the charge did not go through, empty means it never tried. |

`items` counts services, add-ons and domains that renew, and `renewal_total` adds up what they renew for, in the client's currency. Free items, one-time items and domains set to Do Not Renew are left out. Clients on bank transfer or any other gateway that is not a card gateway are left out too.

## Seen on our own installs

- Query 1 found one client on each install. One had their last card deleted by the monthly clean-up in 2023 and still has seven items set to the card gateway. The other never saved a card.
- Query 2 found one client on the US install: the only card expires on December 31 and the renewal is due on February 4. There is still time to ask for a new card.
- Queries 3 and 4 returned nothing on either.

## Before you act

- Run on a copy of the database or with a read-only user.
- Rows from query 1 or 2: ask the client to add a card under Billing > Payment Methods in the client area. Never ask for card numbers by e-mail or ticket.
- Client prefers to pay by hand? Change the payment method on the service and on the open invoice, so the next one does not wait for a card.
- Card on another gateway: a token saved by one gateway is not valid for another. Ask your gateway whether the tokens can be moved before you ask every client to type the card again.
- Rows from query 3: someone ticked that box, often because the client asked. Check the notes in the profile before you untick it.
- Rows from query 4 with a date: open Billing > Gateway Log and read the decline reason. With no date: check that the daily cron runs, then try **Attempt Capture** on the invoice.
- Look at Payment Capture Settings under Configuration > System Settings > Automation Settings. **Attempt Only Once** stops after one decline. **Retry Every Week For** at 0 tries every day; any other number tries weekly for that many weeks and then stops. **Do Not Remove CC on Expiry** keeps expired cards on file.
- **CC Expiry Notices Date** is 25 by default, so a client whose card expires on the 31st gets about a week's notice. A lower day gives them more time.

## Limits

A gateway counts as a card gateway when WHMCS stores its type as `CC`. Some gateways that also take cards, such as a payment page the client opens from the invoice, use another type and are not listed. Some modules save cards under a different gateway name than the one on the service: if query 1 shows `cards_on_other_gateways` for clients who are charged normally, that is why. Banks sometimes renew a card behind the same token, so an expired date in WHMCS does not always mean a decline. The queries need WHMCS 8 or later, where saved cards live in `tblpaymethods`. They read card expiry dates only, never the stored card data.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: the stuck cases plus the ones that must not match, such as a second card that lasts longer, a saved bank account, a card that expires on the due date itself, a client on bank transfer and a longer card that was deleted) and compares each query with `test/expected-N.sql`. The dates are relative to today, so the expected rows are SQL too.

## Related

- The card was charged and the invoice is still unpaid: [payment-not-recorded](../payment-not-recorded/)
- Clients still on PayPal Basic or Checkout, and records left on a removed gateway: [old-payment-gateway](../old-payment-gateway/)
- Old open invoices nobody will pay: [unpaid-never-paid](../unpaid-never-paid/)
- Overdue invoices the client's own credit already pays: [account-credit](../account-credit/)
- Clients who never get the expiry notice because the e-mail is wrong: [client-email-typos](../client-email-typos/)
- All guides: [WHMCS billing guides](https://www.designmastersolutions.com/whmcs-addons/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the other billing checks: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these four queries.
