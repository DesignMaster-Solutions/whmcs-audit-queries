SELECT 2 AS admin_id, 'support' AS username, 'Support Operator' AS role, CURDATE() - INTERVAL 1 DAY AS last_login
UNION ALL SELECT 9, 'setup', NULL, NULL;
