-- Services older than one billing cycle, due today or later, with no paid invoice at all: someone or something moved the date.
-- invoices = status of the invoices that exist for the service. Empty = none.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.amount, h.billingcycle, h.regdate, h.nextduedate,
       GROUP_CONCAT(DISTINCT i.status ORDER BY i.status SEPARATOR ', ') AS invoices
FROM tblhosting h
LEFT JOIN tblinvoiceitems it ON it.type = 'Hosting' AND it.relid = h.id
LEFT JOIN tblinvoices i ON i.id = it.invoiceid
WHERE h.domainstatus = 'Active' AND h.amount > 0 AND h.nextduedate >= CURDATE() AND h.regdate > '1000-01-01'
  AND h.regdate + INTERVAL CASE h.billingcycle WHEN 'Monthly' THEN 1 WHEN 'Quarterly' THEN 3 WHEN 'Semi-Annually' THEN 6 WHEN 'Annually' THEN 12 WHEN 'Biennially' THEN 24 WHEN 'Triennially' THEN 36 END MONTH < CURDATE()
GROUP BY h.id, h.userid, h.domain, h.amount, h.billingcycle, h.regdate, h.nextduedate
HAVING COALESCE(SUM(i.status = 'Paid'), 0) = 0
ORDER BY h.regdate, h.id;
