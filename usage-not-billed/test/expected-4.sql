SELECT 40 AS service_id, 4 AS client_id, 'nouser.example' AS domain, '' AS username, 'Active' AS status, 'main' AS server, NULL AS last_read, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00') AS server_read
UNION ALL SELECT 41, 4, 'stopped.example', 'stopped', 'Suspended', 'main', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00') - INTERVAL 4 DAY, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00')
UNION ALL SELECT 46, 4, 'tendaysold.example', 'tendaysold', 'Active', 'main', NULL, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00');
