-- Invoices with more than one late fee. WHMCS describes its late fee as a one-time charge.
-- WHMCS 9 books the late fee as a debit note in tblaccounts, older versions add a LateFee line to the invoice. Both are read.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.status, i.duedate, i.total, f.fees, f.fee AS fees_total
FROM tblinvoices i
JOIN (
  SELECT x.invoiceid, COUNT(*) AS fees, SUM(x.amount) AS fee
  FROM (
    SELECT invoiceid, amountout AS amount FROM tblaccounts
    WHERE gateway = '' AND amountout > 0 AND description LIKE '%Debit Note for Late Fees%'
    UNION ALL
    SELECT invoiceid, amount FROM tblinvoiceitems WHERE type = 'LateFee' AND amount > 0
  ) x
  GROUP BY x.invoiceid
) f ON f.invoiceid = i.id
WHERE f.fees > 1
ORDER BY i.id DESC;
