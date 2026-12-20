SELECT 25 AS id, 3 AS userid, 99 AS hostingid, 'Old SSL' AS addon, CURDATE() + INTERVAL 20 DAY AS nextduedate, 25.00 AS recurring, 0 AS client_deleted
UNION ALL SELECT 26, 9, 98, 'Daily Backup', CURDATE() - INTERVAL 8 YEAR, 3.00, 1;
