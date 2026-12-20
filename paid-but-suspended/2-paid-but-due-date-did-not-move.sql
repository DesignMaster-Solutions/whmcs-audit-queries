-- The invoice for the service's current next due date is Paid, but the date never moved: the next cron run suspends a client who paid.
-- Payments from the last two days are left out, so a cron that has not run yet does not show up.
-- Read only. Run on a copy of the database.
SELECT h.id, h.userid, h.domain, h.nextduedate, i.id AS invoice_id, i.datepaid
FROM tblinvoiceitems ii
JOIN tblinvoices i ON i.id = ii.invoiceid
JOIN tblhosting h ON h.id = ii.relid
WHERE ii.type = 'Hosting' AND i.status = 'Paid' AND ii.duedate = h.nextduedate
  AND h.domainstatus IN ('Active', 'Suspended')
  AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND i.datepaid < CURDATE() - INTERVAL 2 DAY
ORDER BY h.id, i.id;
