-- Billable items left on "Don't Invoice for Now": the work was recorded and WHMCS will never bill it until someone changes that.
-- Read only. Run on a copy of the database.
SELECT b.id AS item_id, b.userid, b.description, b.hours, b.amount
FROM tblbillableitems b
WHERE b.invoiceaction = 0 AND b.invoicecount = 0 AND b.amount <> 0
ORDER BY b.amount DESC, b.id;
