-- Enabled admins who log in with only a password. WHMCS keeps the second factor in authmodule; empty means none.
-- Read only. Run on a copy of the database.
SELECT a.id AS admin_id, a.username, r.name AS role, DATE(l.last_login) AS last_login
FROM tbladmins a
LEFT JOIN tbladminroles r ON r.id = a.roleid
LEFT JOIN (SELECT adminusername, MAX(logintime) AS last_login FROM tbladminlog GROUP BY adminusername) AS l ON l.adminusername = a.username
WHERE a.disabled = 0 AND a.authmodule = ''
ORDER BY a.id;
