-- Usernames in the admin log that no admin account has today: the account was deleted or renamed after it was used.
-- Read only. Run on a copy of the database.
SELECT l.adminusername AS username, COUNT(*) AS logins, DATE(MIN(l.logintime)) AS first_login, DATE(MAX(l.logintime)) AS last_login,
       COUNT(DISTINCT l.ipaddress) AS ip_addresses, MAX(l.ipaddress) AS one_ip
FROM tbladminlog l
LEFT JOIN tbladmins a ON a.username = l.adminusername
WHERE a.id IS NULL
GROUP BY l.adminusername
ORDER BY MAX(l.logintime) DESC, l.adminusername;
