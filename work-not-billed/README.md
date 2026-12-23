# WHMCS billable items and accepted quotes that never became an invoice

Work you do outside a product, such as a migration, an hour of support or a custom project, is billed in WHMCS through a billable item or a quote. Both can sit there finished and never reach an invoice, and nothing shows as overdue because there is no invoice to be late. These read-only queries list them and say why.

| Query | What a row means |
|---|---|
| [1-item-never-scheduled.sql](1-item-never-scheduled.sql) | A billable item left on **Don't Invoice for Now**. WHMCS will not bill it until someone changes that. |
| [2-item-the-cron-missed.sql](2-item-the-cron-missed.sql) | The due date passed, or the item waits for the next cron run, and there is no invoice. `next cron run` rows are normal until the next daily run. |
| [3-no-next-invoice-to-join.sql](3-no-next-invoice-to-join.sql) | An item set to **Add to User's Next Invoice** for a client with nothing renewing in the next 60 days. `next_renewal` NULL means no renewal at all, so there is no invoice for it to join. |
| [4-item-of-a-closed-client.sql](4-item-of-a-closed-client.sql) | An item still waiting on a client who is Inactive, Closed or deleted. |
| [5-invoice-cancelled-or-deleted.sql](5-invoice-cancelled-or-deleted.sql) | WHMCS counts the item as invoiced, but every invoice it was on was cancelled or deleted. |
| [6-recurring-item-ended.sql](6-recurring-item-ended.sql) | A recurring item that reached its number of times in the last 90 days and stopped. Right for a payment plan, wrong for a service the client still gets. |
| [7-accepted-quote-not-invoiced.sql](7-accepted-quote-not-invoiced.sql) | A quote the client accepted, with no invoice that mentions its number or has the same total. `userid` 0 means the quote went to someone who is not a client yet. |

## Why it happens

- **Nobody changed the option.** One admin found new items [defaulting to "don't invoice"](https://whmcs.community/topic/300818-setting-default-invoice-action-on-billable-items/). That topic has a hook that preselects another option.
- **"Next invoice" means the next automatic one.** WHMCS adds the item to [the next automated recurring invoice](https://docs.whmcs.com/9-1/billing-and-invoicing/billable-items-and-time-billing/). A client with one yearly plan can wait eleven months. A client with only one-time work waits forever.
- **Accepting a quote does not invoice it.** WHMCS marks it Accepted and [an admin must click Convert to Invoice](https://docs.whmcs.com/9-1/billing-and-invoicing/quotes/). The client may even [get an e-mail that says the invoice was generated](https://whmcs.community/topic/245813-quotes-accepted-by-client/).
- **The cron did not run**, or stopped halfway. See [cron-not-running](../cron-not-running/).

## What to do with a row

- **Queries 1 and 3**: open the item under Billing > Billable Items and choose Invoice on Next Cron Run, or tick it in the client's Billable Items tab and use Invoice Selected Items.
- **Query 2**: check the cron first. One item is a one-off; many at once mean the daily run is failing. Before you invoice a recurring item by hand, note its schedule: an old report says [doing that removed the recurring settings](https://whmcs.community/topic/118549-recurring-billable-items-question/).
- **Query 4**: decide whether the money is still owed. If not, delete the item. If it is, reopen the client before you bill.
- **Query 5**: find out why the invoice was cancelled. If the work is still owed, create the item again.
- **Query 6**: if the service goes on, raise the number of times or set it to 0 for no limit.
- **Query 7**: open the quote, check the client's invoices, then click Convert to Invoice. If the deal fell through, set the stage to Lost or Dead.

Billing work from long ago is a conversation to have with the client before the invoice arrives.

## Limits

- Items with an amount of 0.00 are skipped in every query.
- Query 2 cannot say how long a `next cron run` item has waited, because WHMCS stores no creation date for it. Run it again tomorrow: a row that is still there is stuck.
- Query 3 looks at active services, add-ons and domains. A client whose only recurring charge is another billable item is listed too.
- Query 7 has to infer the link, since the quote does not store its invoice. A quote billed by hand for a different amount shows up, and one whose total matches an unrelated invoice does not.

## What it found on our own installs

Nothing, because neither of our two installs uses billable items or quotes. The queries run there without errors, but they have only been seen finding rows on the synthetic data. If one lists something wrong on yours, [tell us](https://github.com/DesignMaster-Solutions/whmcs-audit-queries/issues/new?template=query-wrong-result.yml).

## Test

`../test.sh work-not-billed` loads [test/fixture.sql](test/fixture.sql) (synthetic: the broken cases plus the ones that must not match, such as an item not due yet, a recurring item on schedule, a client who renews in ten days, a cancelled invoice replaced by a paid one and an invoice for quote 80 next to quote 8) and compares each query with `test/expected-N`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- Services, add-ons and domains that are never invoiced: [unbilled-services](../unbilled-services/)
- Upgrades applied and never paid: [upgrades-not-applied](../upgrades-not-applied/)
- Guide: [Find the services WHMCS never invoices](https://www.designmastersolutions.com/whmcs-addons/find-unbilled-services/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, for the rest of the billing side: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs inside the WHMCS admin and shows how many records each check finds. It does not include these seven queries.
