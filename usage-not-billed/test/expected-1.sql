SELECT 4 AS service_id, 1 AS client_id, 'deleted.example' AS domain, 'Metric deleted' AS product, 1700 AS disk_mb, 1000 AS disk_limit_mb, 5 AS bandwidth_mb, 0 AS bandwidth_limit_mb, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00') AS read_at
UNION ALL SELECT 1, 1, 'disk.example', 'Basic', 1500, 1000, 5, 0, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00')
UNION ALL SELECT 5, 1, 'mail.example', 'Mailboxes only', 1200, 1000, 5, 0, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00')
UNION ALL SELECT 3, 1, 'hidden.example', 'Metric turned off', 1001, 1000, 5, 0, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00')
UNION ALL SELECT 2, 1, 'bw.example', 'Stray zero', 10, 1000, 900, 800, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00');
