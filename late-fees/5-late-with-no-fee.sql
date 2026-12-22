-- Late fees are on, the invoice went past Add Late Fee Days, and no fee was added. Last 12 months, still open or paid late.
-- Clients with late fees turned off in the profile are left out, and so are Add Funds and mass payment invoices.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.status, i.duedate,
       DATEDIFF(CASE WHEN i.status = 'Paid' THEN i.datepaid ELSE CURDATE() END, i.duedate) AS days_late,
       s.fee_days AS add_late_fee_days, i.total
FROM tblinvoices i
JOIN tblclients c ON c.id = i.userid AND c.latefeeoveride = 0
JOIN (
  SELECT CAST(COALESCE(MAX(CASE WHEN setting = 'AddLateFeeDays' THEN value END), '0') AS SIGNED) AS fee_days,
         CAST(COALESCE(MAX(CASE WHEN setting = 'InvoiceLateFeeAmount' THEN value END), '0') AS DECIMAL(10,2)) AS fee_amount
  FROM tblconfiguration
  WHERE setting IN ('AddLateFeeDays', 'InvoiceLateFeeAmount')
) s ON s.fee_amount > 0
WHERE i.status IN ('Unpaid', 'Overdue', 'Paid') AND i.total > 0
  AND i.duedate >= CURDATE() - INTERVAL 12 MONTH
  AND DATEDIFF(CASE WHEN i.status = 'Paid' THEN i.datepaid ELSE CURDATE() END, i.duedate) > s.fee_days + 1
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems l WHERE l.invoiceid = i.id AND l.type IN ('LateFee', 'AddFunds', 'Invoice'))
  AND NOT EXISTS (SELECT 1 FROM tblaccounts a WHERE a.invoiceid = i.id AND a.gateway = '' AND a.description LIKE '%Debit Note for Late Fees%')
ORDER BY i.duedate, i.id;
