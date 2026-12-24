-- Renewal invoices WHMCS marked as Paid more than once. Each time moves the next due date one cycle ahead, so a period can go unbilled.
-- payments = payments recorded on the invoice. Covers only what is still in the Activity Log.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.status, i.total, l.times_marked_paid, l.first_time, l.last_time,
       (SELECT COUNT(*) FROM tblaccounts t WHERE t.invoiceid = i.id AND t.amountin > 0) AS payments,
       (SELECT GROUP_CONCAT(DISTINCT CONCAT(it.type, ' ', it.relid) ORDER BY it.type, it.relid SEPARATOR ', ')
        FROM tblinvoiceitems it
        WHERE it.invoiceid = i.id AND it.type IN ('Hosting', 'Addon', 'Domain')) AS renews
FROM (
  SELECT CAST(SUBSTRING(description, LOCATE(' ID: ', description) + 5) AS UNSIGNED) AS invoice_id,
         COUNT(*) AS times_marked_paid, MIN(date) AS first_time, MAX(date) AS last_time
  FROM tblactivitylog
  WHERE description LIKE 'Invoice Marked Paid - Invoice ID: %'
  GROUP BY invoice_id
  HAVING COUNT(*) > 1
) l
JOIN tblinvoices i ON i.id = l.invoice_id
WHERE EXISTS (SELECT 1 FROM tblinvoiceitems it WHERE it.invoiceid = i.id AND it.type IN ('Hosting', 'Addon', 'Domain'))
ORDER BY l.last_time DESC, i.id;
