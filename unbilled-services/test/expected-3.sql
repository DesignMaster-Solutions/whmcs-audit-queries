SELECT 'addon' AS kind, 23 AS id, 1 AS userid, 'Daily Backup' AS item, CURDATE() + INTERVAL 36 YEAR AS nextduedate, 3.00 AS amount
UNION ALL SELECT 'service', 9, 2, 'typo.example', CURDATE() + INTERVAL 36 YEAR, 15.00;
