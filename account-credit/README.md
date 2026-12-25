# WHMCS account credit that is wrong or never used

Client credit is money WHMCS owes the client. It goes wrong in three quiet ways: it sits unused while the same client is chased for an overdue invoice, it was created by an "Overpayment" that never happened, or the balance no longer matches the credit log. These read-only queries find each one.

| Query | What a row means |
|---|---|
| [1-overdue-while-credit-covers.sql](1-overdue-while-credit-covers.sql) | An overdue invoice the client's own credit already pays. Credit is applied oldest invoice first, so one balance is never counted twice (`credit_used` is the running total). WHMCS uses credit when it creates an invoice or when someone clicks Apply Credit, so credit added later is left alone while reminders and suspension go out. |
| [2-overpayment-credit-with-no-money.sql](2-overpayment-credit-with-no-money.sql) | An "Invoice #N Overpayment" credit larger than what the gateways paid above the invoice total. The usual story: the invoice was cancelled (or closed with a credit note in WHMCS 9) and the client paid it afterwards, so the whole payment became credit on top of the renewal it already bought. `unexplained` is capped at today's balance, so credit already removed or spent is left out. |
| [3-balance-not-in-credit-log.sql](3-balance-not-in-credit-log.sql) | The balance on the client differs from the sum of the credit log (Billing > Credit). Everything WHMCS does with credit writes a log line, so the gap came from an import, a direct database edit or a module that wrote the balance without logging it. |

## Before you act

- Run on a copy of the database or with a read-only user.
- Query 1: open the invoice and use Apply Credit (Options tab), or let the client click Apply Credit in the client area. Do not mark it Paid by hand: that skips the credit log and the balance stays.
- Query 2: confirm in the gateway that there was one real payment. If so, the extra credit is not owed. Remove it on the client with Billing > Credit > Remove Credit and write the invoice number in the description, so the log explains it. If the client paid twice for real, the credit is theirs: leave it or refund it in the gateway.
- Query 3: before fixing the number, ask where it came from. If the client is owed the balance, add one log line for the difference (Add Credit / Remove Credit changes the balance too, so adjust in two steps or note it). If not, remove the extra. Either way the log should explain the balance afterwards.
- Partial payments, refunds (`amountout`) and payments with credit itself (gateway `credit`) are counted the way WHMCS counts them. In query 1 so are the credit and late fee notes of WHMCS 9; before December 23, 2026 it ignored them and could miss an invoice with credit already on it.
- The credit balance each client had on a past day, such as December 31: [year-end-accounting](../year-end-accounting/).
- Credit from a mass payment that never reached the invoice: [mass-payment](../mass-payment/).
- Checking whether the December 2026 WHMCS security flaw was used on you: [cve-2026-138269](../cve-2026-138269/).

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: two invoices covered by one balance and a third it does not reach, a part-paid invoice, a phantom overpayment, one already removed, one partly spent, a real overpayment, a balance with no log, plus the ones that must not match: no credit, a future invoice, a cancelled one, credit too small) and compares each query with `test/expected-N`. Query 1 looks back from today, so its expected rows are SQL.

## Full guide and the addon

- Step-by-step guide, including reconciling credit after a refund: [Find duplicate payments in WHMCS](https://www.designmastersolutions.com/whmcs-addons/find-duplicate-payments/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Free, to see the numbers first: [Brasa Billing Audit Lite](https://marketplace.whmcs.com/product/9476-brasa-billing-audit-lite?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs the billing checks inside the WHMCS admin and shows how many records each one finds and the amount per currency. It never changes a record.
- Queries 1 and 2 as checks inside the WHMCS admin, with a link to each invoice and an e-mail when a new one appears: [Brasa Billing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9273-brasa-billing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
