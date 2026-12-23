-- Open invoices the client was never told about: no e-mail logged since the invoice date names its ID or its number.
-- Invoices from today, and those older than the first e-mail still in the log, are left out.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.date AS invoice_date, i.duedate, i.total, i.paymentmethod,
       (SELECT COUNT(*) FROM tblemails e WHERE e.userid = i.userid AND e.date >= i.date) AS other_emails_since
FROM tblinvoices i
WHERE i.status IN ('Unpaid', 'Overdue', 'Payment Pending') AND i.total > 0
  AND i.date < CURDATE()
  AND i.date >= (SELECT DATE(MIN(date)) FROM tblemails)
  AND NOT EXISTS (
    SELECT 1 FROM tblemails e
    WHERE e.userid = i.userid AND e.date >= i.date
      AND (CONCAT_WS(' ', e.subject, e.message) REGEXP CONCAT('(^|[^0-9])', i.id, '([^0-9]|$)')
           OR (i.invoicenum <> '' AND LOCATE(i.invoicenum, CONCAT_WS(' ', e.subject, e.message)) > 0))
  )
ORDER BY i.duedate, i.id;
