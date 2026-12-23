-- Invoices marked Paid although the late fee, or part of it, never came in and no credit note waived it.
-- Invoices with a refund are left out: giving the fee back looks the same.
-- WHMCS 9 books the late fee as a debit note in tblaccounts, older versions add a LateFee line to the invoice. Both are read.
-- total already has the credit WHMCS 8 applied taken off; WHMCS 9 books credit as a note in tblaccounts, which is in net.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, CASE WHEN i.datepaid > '1971-01-01' THEN i.datepaid END AS marked_paid_on, i.paymentmethod, i.total, f.fee AS late_fee,
       i.total - m.net AS still_owed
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
JOIN (
  SELECT invoiceid, SUM(amountin - amountout) AS net,
         SUM(CASE WHEN gateway <> '' THEN amountout ELSE 0 END) AS refunded
  FROM tblaccounts
  GROUP BY invoiceid
) m ON m.invoiceid = i.id
WHERE i.status = 'Paid' AND m.refunded = 0
  AND i.total - m.net > 0.01
  AND i.total - m.net <= f.fee + 0.01
ORDER BY i.id DESC;
