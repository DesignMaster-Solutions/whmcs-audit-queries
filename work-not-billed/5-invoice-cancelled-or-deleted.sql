-- One-off billable items WHMCS counts as invoiced, but every invoice they were on was cancelled or deleted.
-- They sit in the invoiced list, so nobody looks at them again.
-- Read only. Run on a copy of the database.
SELECT b.id AS item_id, b.userid, b.description, b.amount, COALESCE(x.cancelled_invoices, 'deleted') AS cancelled_invoices
FROM tblbillableitems b
LEFT JOIN (
  SELECT ii.relid, GROUP_CONCAT(i.id ORDER BY i.id SEPARATOR ', ') AS cancelled_invoices, SUM(i.status <> 'Cancelled') AS live
  FROM tblinvoiceitems ii
  JOIN tblinvoices i ON i.id = ii.invoiceid
  WHERE ii.type = 'Item'
  GROUP BY ii.relid
) x ON x.relid = b.id
WHERE b.invoiceaction <> 4 AND b.invoicecount > 0 AND b.amount <> 0 AND COALESCE(x.live, 0) = 0
ORDER BY b.amount DESC, b.id;
