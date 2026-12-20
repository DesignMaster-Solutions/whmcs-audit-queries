SELECT 'addon' AS kind, 21 AS id, 1 AS userid, 'Daily Backup' AS item, CURDATE() - INTERVAL 30 DAY AS nextduedate, 3.00 AS amount
UNION ALL SELECT 'addon', 26, 9, 'Daily Backup', CURDATE() - INTERVAL 8 YEAR, 3.00
UNION ALL SELECT 'domain', 31, 1, 'lapsed.example', CURDATE() - INTERVAL 12 DAY, 15.00
UNION ALL SELECT 'service', 1, 1, 'cancelled.example', CURDATE() - INTERVAL 40 DAY, 10.00
UNION ALL SELECT 'service', 12, 3, 'sameid.example', CURDATE() - INTERVAL 9 DAY, 20.00;
