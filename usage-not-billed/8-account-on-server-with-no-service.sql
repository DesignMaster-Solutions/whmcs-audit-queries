-- Accounts WHMCS still finds on the server, with no active or suspended service for that domain in WHMCS: hosted and billed to nobody.
-- closed_service_id = a cancelled or terminated service with the same domain. open_elsewhere = an open service with that domain on another server.
-- Read only. Run on a copy of the database.
SELECT t.server_id, s.name AS server, t.tenant AS account_domain, t.updated_at AS last_seen,
       (SELECT MAX(h.id) FROM tblhosting h WHERE h.domain = t.tenant AND h.domainstatus IN ('Cancelled', 'Terminated', 'Fraud', 'Completed')) AS closed_service_id,
       (SELECT MAX(h.id) FROM tblhosting h WHERE h.domain = t.tenant AND h.domainstatus IN ('Active', 'Suspended', 'Pending')) AS open_elsewhere
FROM tblserver_tenants t
JOIN tblservers s ON s.id = t.server_id
WHERE t.updated_at >= (SELECT MAX(x.updated_at) FROM tblserver_tenants x WHERE x.server_id = t.server_id) - INTERVAL 1 DAY
  AND NOT EXISTS (SELECT 1 FROM tblhosting h WHERE h.server = t.server_id AND h.domain = t.tenant AND h.domainstatus IN ('Active', 'Suspended', 'Pending'))
ORDER BY closed_service_id IS NULL, t.server_id, t.tenant;
