-- Active SSL certificates the client has paid for whose latest order is not Completed: never configured, waiting for the certificate authority, cancelled or expired.
-- "Awaiting Configuration" = nobody sent the CSR yet. The other open statuses are waiting for domain or company validation.
-- Longest wait first. Click Check Status on the service before you act: the certificate may be out while WHMCS still shows the old status.
-- Read only. Run on a copy of the database.
SELECT s.id AS ssl_order_id, h.userid AS client_id, h.id AS service_id, NULLIF(s.addon_id, 0) AS addon_id,
       CASE WHEN s.addon_id > 0 THEN COALESCE(NULLIF(ha.name, ''), a.name) ELSE p.name END AS product, h.domain,
       s.status AS ssl_status, h.domainstatus AS service_status, DATE(MIN(i.datepaid)) AS first_paid, DATE(MAX(i.datepaid)) AS last_paid, SUM(ii.amount) AS total_paid
FROM tblsslorders s
JOIN tblhosting h ON h.id = s.serviceid
LEFT JOIN tblproducts p ON p.id = h.packageid
LEFT JOIN tblhostingaddons ha ON ha.id = s.addon_id
LEFT JOIN tbladdons a ON a.id = ha.addonid
JOIN tblinvoiceitems ii ON (s.addon_id = 0 AND ii.type = 'Hosting' AND ii.relid = s.serviceid) OR (s.addon_id > 0 AND ii.type = 'Addon' AND ii.relid = s.addon_id)
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE s.status <> 'Completed' AND i.status = 'Paid' AND ii.amount > 0
  AND CASE WHEN s.addon_id > 0 THEN ha.status ELSE h.domainstatus END = 'Active'
  AND NOT EXISTS (SELECT 1 FROM tblsslorders n WHERE n.serviceid = s.serviceid AND n.addon_id = s.addon_id AND n.id > s.id)
GROUP BY s.id, h.userid, h.id, s.addon_id, ha.name, a.name, p.name, h.domain, s.status, h.domainstatus
ORDER BY first_paid, s.id;
