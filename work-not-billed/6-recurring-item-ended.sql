-- Recurring billable items that reached their "Recur ... for N Times" limit in the last 90 days: WHMCS stopped billing them.
-- Fine for a payment plan. A mistake if the client is still getting the service.
-- Read only. Run on a copy of the database.
SELECT b.id AS item_id, b.userid, b.description, b.amount, b.recur, b.recurcycle, b.recurfor AS times, MAX(i.date) AS last_invoice
FROM tblbillableitems b
JOIN tblclients c ON c.id = b.userid AND c.status = 'Active'
JOIN tblinvoiceitems ii ON ii.type = 'Item' AND ii.relid = b.id
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE b.invoiceaction = 4 AND b.recurfor > 0 AND b.invoicecount >= b.recurfor AND b.amount <> 0
GROUP BY b.id, b.userid, b.description, b.amount, b.recur, b.recurcycle, b.recurfor
HAVING MAX(i.date) >= CURDATE() - INTERVAL 90 DAY
ORDER BY last_invoice DESC, b.id;
