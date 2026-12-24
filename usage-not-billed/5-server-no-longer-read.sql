-- cPanel, Plesk and DirectAdmin servers with active services and no usage reading in the last 3 days.
-- Read only. Run on a copy of the database.
SELECT s.id AS server_id, s.name AS server, s.type AS module, s.disabled, COUNT(*) AS active_services,
       CASE WHEN MAX(h.lastupdate) > '1000-01-01' THEN MAX(h.lastupdate) END AS last_read
FROM tblservers s
JOIN tblhosting h ON h.server = s.id AND h.domainstatus = 'Active'
WHERE s.type IN ('cpanel', 'plesk', 'directadmin')
GROUP BY s.id, s.name, s.type, s.disabled
HAVING MAX(h.lastupdate) < NOW() - INTERVAL 3 DAY
ORDER BY active_services DESC, s.id;
