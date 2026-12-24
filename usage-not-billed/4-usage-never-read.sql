-- Services on a server WHMCS does read, whose own usage was never read or stopped being read: no usage, so nothing to bill.
-- An empty username is the usual reason. An account removed or renamed on the server is the other one.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.username, h.domainstatus AS status, s.name AS server,
       CASE WHEN h.lastupdate > '1000-01-01' THEN h.lastupdate END AS last_read, r.server_read
FROM tblhosting h
JOIN tblservers s ON s.id = h.server
JOIN (SELECT server, MAX(lastupdate) AS server_read FROM tblhosting GROUP BY server) r ON r.server = h.server
WHERE h.domainstatus IN ('Active', 'Suspended')
  AND h.regdate < CURDATE() - INTERVAL 3 DAY
  AND h.lastupdate < r.server_read - INTERVAL 3 DAY
ORDER BY h.server, h.id;
