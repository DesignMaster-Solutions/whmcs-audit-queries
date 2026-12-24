-- Admin accounts and API credentials created in the last 90 days. You should recognise every one.
-- status shows the ones already disabled or deleted: someone who cleans up after themselves leaves those.
-- Read only. Run on a copy of the database.
SELECT n.what, n.id, n.name, n.belongs_to, DATE(n.created_at) AS created, n.status
FROM (
  SELECT 'admin' AS what, a.id, a.username AS name, r.name AS belongs_to, a.created_at, IF(a.disabled = 0, 'enabled', 'disabled') AS status
  FROM tbladmins a LEFT JOIN tbladminroles r ON r.id = a.roleid
  UNION ALL
  SELECT 'api credential', d.id, d.description, a.username, d.created_at, IF(d.deleted_at IS NULL, 'enabled', 'deleted')
  FROM tbldeviceauth d LEFT JOIN tbladmins a ON a.id = d.user_id
  WHERE d.is_admin = 1
) AS n
WHERE n.created_at >= CURDATE() - INTERVAL 90 DAY
ORDER BY n.created_at DESC, n.what, n.id;
