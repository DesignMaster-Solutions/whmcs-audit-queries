SELECT 1 AS server_id, 'main' AS server, 'cancelled.example' AS account_domain, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00') AS last_seen, 80 AS closed_service_id, NULL AS open_elsewhere
UNION ALL SELECT 1, 'main', 'aaa.example', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00'), NULL, NULL
UNION ALL SELECT 1, 'main', 'half.example', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00'), NULL, 85
UNION ALL SELECT 1, 'main', 'moved.example', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00'), NULL, 86
UNION ALL SELECT 1, 'main', 'nobody.example', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00') - INTERVAL 12 HOUR, NULL, NULL
UNION ALL SELECT 2, 'old box', 'oldserver.example', TIMESTAMP('2026-02-01 09:00:00'), NULL, NULL;
