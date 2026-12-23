-- Live services whose module works on a server, but no server is set on them, or the one that was set no longer exists.
-- WHMCS has nowhere to send Create, Suspend or Terminate. An empty username usually means the account was never created.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, p.name AS product, p.servertype AS module, h.domainstatus AS status, h.regdate, h.domain, h.username,
       CASE WHEN h.server = 0 THEN 'none' ELSE CONCAT('deleted (ID ', h.server, ')') END AS server
FROM tblhosting h
JOIN tblproducts p ON p.id = h.packageid
LEFT JOIN tblservers s ON s.id = h.server
WHERE h.domainstatus IN ('Active', 'Suspended') AND p.servertype <> '' AND s.id IS NULL
  AND (h.server > 0 OR EXISTS (SELECT 1 FROM tblservers t WHERE t.type = p.servertype))
ORDER BY h.username <> '', h.id;
