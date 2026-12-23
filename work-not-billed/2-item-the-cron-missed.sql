-- Billable items whose turn to be invoiced has come and there is no invoice.
-- "next cron run" items are normal until the next daily run. Still here the day after? The cron is not billing them.
-- For a recurring item, invoices_so_far is how many it already had before it stopped.
-- Read only. Run on a copy of the database.
SELECT b.id AS item_id, b.userid, b.description, b.amount,
       CASE b.invoiceaction WHEN 1 THEN 'next cron run' WHEN 3 THEN 'due date passed' ELSE 'recurring, due date passed' END AS waiting_for,
       b.duedate, b.invoicecount AS invoices_so_far
FROM tblbillableitems b
WHERE b.amount <> 0
  AND ((b.invoiceaction = 1 AND b.invoicecount = 0)
    OR (b.invoiceaction = 3 AND b.invoicecount = 0 AND b.duedate < CURDATE())
    OR (b.invoiceaction = 4 AND (b.recurfor = 0 OR b.invoicecount < b.recurfor) AND b.duedate < CURDATE()))
ORDER BY b.invoiceaction = 1, b.duedate, b.id;
