-- Open invoices with a payment that does not cover the total: a gateway fee, a currency conversion or a wrong amount.
-- billed_later = debit notes WHMCS 9 adds for late fees; they raise what is owed.
-- Read only. Run on a copy of the database.
SELECT x.*, x.total + x.billed_later - x.received AS still_open
FROM (
  SELECT i.id AS invoice_id, i.userid AS client_id, i.status, i.duedate, i.total,
         SUM(CASE WHEN a.gateway NOT IN ('', 'credit') THEN a.amountin - a.amountout ELSE 0 END) AS received,
         SUM(CASE WHEN a.gateway = '' AND a.description NOT LIKE '%Overpayment%' THEN a.amountout ELSE 0 END) AS billed_later
  FROM tblinvoices i
  JOIN tblaccounts a ON a.invoiceid = i.id
  WHERE i.status IN ('Unpaid', 'Payment Pending', 'Collections') AND i.total > 0
  GROUP BY i.id, i.userid, i.status, i.duedate, i.total
) x
WHERE x.received > 0 AND x.received < x.total + x.billed_later - 0.01
ORDER BY still_open, x.invoice_id;
