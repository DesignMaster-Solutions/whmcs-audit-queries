-- Overdue invoices past the day of the first overdue notice, with no e-mail naming the invoice since the due date.
-- Clients with overdue notices turned off in the profile are left out (query 2 lists them).
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.duedate, i.total, i.paymentmethod, s.first_notice_days
FROM tblinvoices i
JOIN tblclients c ON c.id = i.userid AND c.overideduenotices = 0
JOIN (
  SELECT MIN(CAST(value AS SIGNED)) AS first_notice_days FROM tblconfiguration
  WHERE setting IN ('SendFirstOverdueInvoiceReminder', 'SendSecondOverdueInvoiceReminder', 'SendThirdOverdueInvoiceReminder')
    AND value NOT IN ('', '0')
) s ON DATEDIFF(CURDATE(), i.duedate) > s.first_notice_days + 1
WHERE i.status IN ('Unpaid', 'Overdue') AND i.total > 0
  AND i.duedate >= (SELECT DATE(MIN(date)) FROM tblemails)
  AND NOT EXISTS (
    SELECT 1 FROM tblemails e
    WHERE e.userid = i.userid AND e.date >= i.duedate
      AND (CONCAT_WS(' ', e.subject, e.message) REGEXP CONCAT('(^|[^0-9])', i.id, '([^0-9]|$)')
           OR (i.invoicenum <> '' AND LOCATE(i.invoicenum, CONCAT_WS(' ', e.subject, e.message)) > 0))
  )
ORDER BY i.duedate, i.id;
