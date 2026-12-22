-- Late fees charged to a client who was not late: added on the due date or before it, or kept on an invoice paid in time.
-- days_after_due = 0 on many rows means Add Late Fee Days is empty or 0. A negative number means the due date was moved after the fee.
-- fee_added_on is empty for fees older than WHMCS 9: they are lines on the invoice with no date of their own.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.status, i.duedate, f.fee_added_on,
       DATEDIFF(f.fee_added_on, i.duedate) AS days_after_due,
       CASE WHEN i.datepaid > '1971-01-01' THEN DATE(i.datepaid) END AS paid_on, f.fee AS late_fee
FROM tblinvoices i
JOIN (
  SELECT invoiceid, DATE(date) AS fee_added_on, amountout AS fee FROM tblaccounts
  WHERE gateway = '' AND amountout > 0 AND description LIKE '%Debit Note for Late Fees%'
  UNION ALL
  SELECT invoiceid, NULL, amount FROM tblinvoiceitems WHERE type = 'LateFee' AND amount > 0
) f ON f.invoiceid = i.id
WHERE f.fee_added_on <= i.duedate
   OR (f.fee_added_on IS NULL AND i.status = 'Paid' AND i.datepaid > '1971-01-01' AND DATE(i.datepaid) <= i.duedate)
ORDER BY i.id DESC;
