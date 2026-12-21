-- "Invoice #N Overpayment" credit larger than what the gateways really paid above the invoice total, still sitting on the balance.
-- Typical cause: an invoice cancelled (or closed with a credit note in WHMCS 9) and paid afterwards, so the whole payment turned into credit.
-- "unexplained" is capped at today's balance, so credit already removed or spent is not reported again.
-- Read only. Run on a copy of the database.
SELECT o.client_id, o.invoice_id, i.status, i.total AS invoice_total, COALESCE(m.received, 0) AS received, o.credited, c.credit AS balance_now,
       LEAST(o.credited - GREATEST(0, COALESCE(m.received, 0) - i.total), c.credit) AS unexplained
FROM (
  SELECT clientid AS client_id, CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(description, '#', -1), ' ', 1) AS UNSIGNED) AS invoice_id, SUM(amount) AS credited
  FROM tblcredit
  WHERE description LIKE 'Invoice #% Overpayment%' AND amount > 0
  GROUP BY clientid, invoice_id
) AS o
JOIN tblinvoices i ON i.id = o.invoice_id
JOIN tblclients c ON c.id = o.client_id
LEFT JOIN (
  SELECT invoiceid, SUM(amountin - amountout) AS received FROM tblaccounts WHERE gateway NOT IN ('', 'credit') GROUP BY invoiceid
) AS m ON m.invoiceid = i.id
WHERE LEAST(o.credited - GREATEST(0, COALESCE(m.received, 0) - i.total), c.credit) > 0.01
ORDER BY unexplained DESC, o.invoice_id;
