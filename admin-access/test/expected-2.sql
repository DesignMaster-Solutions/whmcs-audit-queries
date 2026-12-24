SELECT 3 AS admin_id, 'contractor' AS username, 'Full Administrator' AS role, CURDATE() - INTERVAL 91 DAY AS last_login
UNION ALL SELECT 4, 'never', NULL, NULL
UNION ALL SELECT 9, 'setup', NULL, NULL;
