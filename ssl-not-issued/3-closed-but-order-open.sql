-- SSL orders still open although the service or add-on was cancelled, terminated, marked as fraud or deleted.
-- Cancelling in WHMCS may leave the order as it was, so the certificate can still be configured or issued. Some providers charge you only then.
-- Read only. Run on a copy of the database.
SELECT s.id AS ssl_order_id, s.userid AS client_id, s.serviceid AS service_id, NULLIF(s.addon_id, 0) AS addon_id,
       CASE WHEN s.addon_id > 0 THEN COALESCE(NULLIF(ha.name, ''), a.name) ELSE p.name END AS product, h.domain, s.module, s.status AS ssl_status,
       CASE WHEN s.addon_id > 0 THEN COALESCE(ha.status, 'Deleted') ELSE COALESCE(h.domainstatus, 'Deleted') END AS item_status
FROM tblsslorders s
LEFT JOIN tblhosting h ON h.id = s.serviceid
LEFT JOIN tblproducts p ON p.id = h.packageid
LEFT JOIN tblhostingaddons ha ON ha.id = s.addon_id
LEFT JOIN tbladdons a ON a.id = ha.addonid
WHERE s.status NOT IN ('Completed', 'Cancelled', 'Expired')
  AND CASE WHEN s.addon_id > 0 THEN COALESCE(ha.status, 'Deleted') ELSE COALESCE(h.domainstatus, 'Deleted') END IN ('Cancelled', 'Terminated', 'Fraud', 'Deleted')
ORDER BY s.id;
