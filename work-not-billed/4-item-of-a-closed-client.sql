-- Billable items still waiting for an invoice on a client who is Inactive, Closed or no longer exists.
-- Read only. Run on a copy of the database.
SELECT b.id AS item_id, b.userid, COALESCE(c.status, 'deleted') AS client_status, b.description, b.amount, b.invoicecount AS invoices_so_far
FROM tblbillableitems b
LEFT JOIN tblclients c ON c.id = b.userid
WHERE (c.id IS NULL OR c.status <> 'Active') AND b.amount <> 0
  AND (b.invoicecount = 0 OR (b.invoiceaction = 4 AND (b.recurfor = 0 OR b.invoicecount < b.recurfor)))
ORDER BY c.id IS NOT NULL, b.id;
