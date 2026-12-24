SELECT 2 AS server_id, 'old box' AS server, 'plesk' AS module, 1 AS disabled, 2 AS active_services, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00') - INTERVAL 8 DAY AS last_read
UNION ALL SELECT 3, 'new box', 'directadmin', 0, 2, NULL
UNION ALL SELECT 7, 'stuck', 'cpanel', 0, 1, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00') - INTERVAL 4 DAY;
