-- Open renewal invoices whose domain line is not the recurring amount the domain has now.
-- difference above 0 = the client is about to pay less than today's amount. If the registrar costs more than "invoiced", you pay the rest.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.status, d.id AS domain_id, d.userid AS client_id, d.domain, d.registrationperiod AS years, it.duedate AS period_starts,
       SUM(it.amount) AS invoiced, d.recurringamount AS recurring_now, d.recurringamount - SUM(it.amount) AS difference
FROM tblinvoices i
JOIN tblinvoiceitems it ON it.invoiceid = i.id AND it.type IN ('Domain', 'PromoDomain')
JOIN tbldomains d ON d.id = it.relid AND d.nextduedate = it.duedate
WHERE i.status IN ('Draft', 'Unpaid', 'Payment Pending', 'Collections')
  AND d.status IN ('Active', 'Grace', 'Redemption', 'Expired')
GROUP BY i.id, i.status, d.id, d.userid, d.domain, d.registrationperiod, it.duedate, d.recurringamount
HAVING SUM(it.amount) <> d.recurringamount
ORDER BY ABS(d.recurringamount - SUM(it.amount)) DESC, i.id, d.id;
