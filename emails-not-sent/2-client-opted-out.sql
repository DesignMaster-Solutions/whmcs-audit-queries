-- Clients with an open invoice whose own profile stops the e-mails: invoice e-mails off with no contact receiving them, or overdue notices off.
-- Needs WHMCS 8 or newer (tblclients.email_preferences).
-- Read only. Run on a copy of the database.
SELECT x.client_id, x.invoice_emails, x.overdue_notices, COUNT(*) AS open_invoices, MIN(i.duedate) AS oldest_due_date
FROM (
  SELECT c.id AS client_id,
         CASE WHEN (REPLACE(REPLACE(c.email_preferences, '"', ''), ' ', '') LIKE '%invoice:0%'
                 OR REPLACE(REPLACE(c.email_preferences, '"', ''), ' ', '') LIKE '%invoice:false%')
               AND NOT EXISTS (SELECT 1 FROM tblcontacts t WHERE t.userid = c.id AND t.invoiceemails = 1)
              THEN 'off' ELSE 'on' END AS invoice_emails,
         CASE WHEN c.overideduenotices = 1 THEN 'off' ELSE 'on' END AS overdue_notices
  FROM tblclients c
) x
JOIN tblinvoices i ON i.userid = x.client_id AND i.status IN ('Unpaid', 'Overdue', 'Payment Pending') AND i.total > 0
WHERE x.invoice_emails = 'off' OR x.overdue_notices = 'off'
GROUP BY x.client_id, x.invoice_emails, x.overdue_notices
ORDER BY oldest_due_date, x.client_id;
