SELECT 1 AS addon_id, 36 AS client_id, 'Daily backup' AS addon, 'Suspended' AS addon_status, '5.00' AS recurring, CURDATE() - INTERVAL 30 DAY AS nextduedate, 30 AS days_overdue, 26 AS service_id, 'paid.test' AS domain, 0 AS suspend_parent
UNION ALL SELECT 5, 33, 'Daily backup', 'Active', '5.00', CURDATE() - INTERVAL 11 DAY, 11, 23, 'once.test', 0
UNION ALL SELECT 4, 32, 'Daily backup', 'Active', '5.00', CURDATE() - INTERVAL 10 DAY, 10, 22, 'free.test', 0
UNION ALL SELECT 3, 19, 'Custom work', 'Active', '7.00', CURDATE() - INTERVAL 9 DAY, 9, 9, 'moved.test', NULL
UNION ALL SELECT 2, 36, 'Second IP', 'Active', '3.00', CURDATE() - INTERVAL 8 DAY, 8, 26, 'paid.test', 1;
