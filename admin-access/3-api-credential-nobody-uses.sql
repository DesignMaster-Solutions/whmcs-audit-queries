-- API credentials that still work and that nothing has used in the last 90 days. A key keeps working after the admin changes password.
-- last_used empty = never used. Keys created in the last 90 days, deleted keys and keys of a disabled or deleted admin are left out.
-- Read only. Run on a copy of the database.
SELECT d.id AS credential_id, a.username AS admin, d.description, DATE(d.created_at) AS created,
       CASE WHEN d.last_access >= '2000-01-01' THEN DATE(d.last_access) END AS last_used
FROM tbldeviceauth d
JOIN tbladmins a ON a.id = d.user_id AND a.disabled = 0
WHERE d.is_admin = 1 AND d.deleted_at IS NULL
  AND d.last_access < CURDATE() - INTERVAL 90 DAY
  AND d.created_at < CURDATE() - INTERVAL 90 DAY
ORDER BY d.id;
