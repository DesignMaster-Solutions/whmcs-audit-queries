-- Unpaid invoices more than 365 days past due, with the credit and payments already on them.
-- Enable Auto Cancellation skips an invoice with a partial payment or applied credit, however old it is.
-- Read only. Run on a copy of the database.
SELECT i.id, i.userid, i.duedate, i.total, i.credit,
       (SELECT COALESCE(SUM(a.amountin), 0) FROM tblaccounts a WHERE a.invoiceid = i.id) AS paid
FROM tblinvoices i
WHERE i.status = 'Unpaid'
  AND i.duedate < CURDATE() - INTERVAL 365 DAY
ORDER BY i.duedate, i.id;
