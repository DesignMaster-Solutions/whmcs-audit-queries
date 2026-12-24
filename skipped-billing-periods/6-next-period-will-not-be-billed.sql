-- Due today or later, WHMCS counts that period as invoiced already, and there is no invoice the client can pay: it is about to be skipped.
-- invoice_status = what happened to the invoice. Empty = it is not there any more (deleted, or never created).
-- Read only. Run on a copy of the database.
SELECT x.kind, x.item_id, x.client_id, x.name, x.amount, x.nextduedate, x.nextinvoicedate, x.invoices AS invoice_status
FROM (
  SELECT 'service' AS kind, h.id AS item_id, h.userid AS client_id, h.domain AS name, h.amount, h.nextduedate, h.nextinvoicedate,
         (SELECT GROUP_CONCAT(DISTINCT i.status ORDER BY i.status SEPARATOR ', ')
          FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid
          WHERE it.type = 'Hosting' AND it.relid = h.id AND it.duedate = h.nextduedate) AS invoices
  FROM tblhosting h
  WHERE h.domainstatus = 'Active' AND h.billingcycle NOT IN ('Free Account', 'One Time')
  UNION ALL
  SELECT 'addon' AS kind, a.id, a.userid, COALESCE(NULLIF(a.name, ''), d.name), a.recurring, a.nextduedate, a.nextinvoicedate,
         (SELECT GROUP_CONCAT(DISTINCT i.status ORDER BY i.status SEPARATOR ', ')
          FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid
          WHERE it.type = 'Addon' AND it.relid = a.id AND it.duedate = a.nextduedate) AS invoices
  FROM tblhostingaddons a LEFT JOIN tbladdons d ON d.id = a.addonid
  WHERE a.status = 'Active' AND a.billingcycle NOT IN ('Free Account', 'Free', 'One Time')
  UNION ALL
  SELECT 'domain' AS kind, d.id, d.userid, d.domain, d.recurringamount, d.nextduedate, d.nextinvoicedate,
         (SELECT GROUP_CONCAT(DISTINCT i.status ORDER BY i.status SEPARATOR ', ')
          FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid
          WHERE it.type IN ('Domain', 'DomainRegister', 'DomainTransfer') AND it.relid = d.id AND it.duedate = d.nextduedate) AS invoices
  FROM tbldomains d
  WHERE d.status = 'Active' AND d.donotrenew = 0
) x
WHERE x.amount > 0 AND x.nextduedate >= CURDATE()
  AND ((x.invoices IS NULL AND x.nextinvoicedate > x.nextduedate) OR x.invoices = 'Cancelled')
ORDER BY x.nextduedate, x.kind, x.item_id;
