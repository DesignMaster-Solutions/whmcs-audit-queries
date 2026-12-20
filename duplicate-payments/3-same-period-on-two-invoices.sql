-- One service, addon or domain period billed on two invoices, at least one still open.
-- Read only. Run on a copy of the database.
SELECT IF(ii.type LIKE 'Domain%', 'Domain', ii.type) AS kind, ii.relid, ii.duedate,
       GROUP_CONCAT(DISTINCT CONCAT('#', i.id, ' ', i.status) ORDER BY i.id) AS invoices
FROM tblinvoiceitems ii
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE ii.type IN ('Hosting', 'Addon', 'Domain', 'DomainRegister', 'DomainRenew', 'DomainTransfer')
  AND ii.relid > 0 AND ii.duedate > '1000-01-01' AND i.total > 0
  AND i.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Paid')
GROUP BY kind, ii.relid, ii.duedate
HAVING COUNT(DISTINCT i.id) > 1 AND SUM(i.status <> 'Paid') > 0;
