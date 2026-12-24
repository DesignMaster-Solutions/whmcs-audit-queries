-- Admins who logged in during the last 30 days from a network they had never used before.
-- Network = first two parts of the address, so a home connection that changes IP every day does not show up each time.
-- Admins whose first login ever is in those 30 days are left out: everything is new for them (see query 4).
-- Read only. Run on a copy of the database.
SELECT n.username, n.network, DATE(n.first_seen) AS first_seen, n.logins, n.one_ip
FROM (
  SELECT adminusername AS username,
         IF(LOCATE(':', ipaddress) > 0, SUBSTRING_INDEX(ipaddress, ':', 2), SUBSTRING_INDEX(ipaddress, '.', 2)) AS network,
         MIN(logintime) AS first_seen, COUNT(*) AS logins, MAX(ipaddress) AS one_ip
  FROM tbladminlog
  GROUP BY adminusername, network
) AS n
JOIN (SELECT adminusername, MIN(logintime) AS first_login FROM tbladminlog GROUP BY adminusername) AS f ON f.adminusername = n.username
WHERE n.first_seen >= CURDATE() - INTERVAL 30 DAY AND f.first_login < CURDATE() - INTERVAL 30 DAY
ORDER BY n.first_seen DESC, n.username, n.network;
