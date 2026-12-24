SELECT 1 AS credential_id, 'owner' AS admin, 'old app' AS description, '2022-01-01' AS created, CURDATE() - INTERVAL 91 DAY AS last_used
UNION ALL SELECT 2, 'owner', 'forgotten', CURDATE() - INTERVAL 91 DAY, NULL;
