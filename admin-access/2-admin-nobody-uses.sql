-- Enabled admins with no login in the last 90 days: people who left, old contractors, test accounts.
-- last_login empty = no login in the admin log at all. Accounts created in the last 90 days are left out.
-- Read only. Run on a copy of the database.
SELECT a.id AS admin_id, a.username, r.name AS role, DATE(l.last_login) AS last_login
FROM tbladmins a
LEFT JOIN tbladminroles r ON r.id = a.roleid
LEFT JOIN (SELECT adminusername, MAX(logintime) AS last_login FROM tbladminlog GROUP BY adminusername) AS l ON l.adminusername = a.username
WHERE a.disabled = 0
  AND (l.last_login IS NULL OR l.last_login < CURDATE() - INTERVAL 90 DAY)
  AND a.created_at < CURDATE() - INTERVAL 90 DAY
ORDER BY a.id;
