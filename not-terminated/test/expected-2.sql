-- Expected rows; dates move with the clock.
SELECT 'addon' AS kind, 1 AS item_id, 5 AS client_id, 'SSL certificate' AS name, 'Active' AS status, 'deleted' AS service_status, CURDATE() - INTERVAL 900 DAY AS nextduedate, 900 AS days_overdue, 120 AS termination_days, NULL AS suspension_override
UNION ALL SELECT 'service', 1, 1, 'neverleaves.example', 'Suspended', 'Suspended', CURDATE() - INTERVAL 200 DAY, 200, 120, 0
UNION ALL SELECT 'service', 4, 2, 'skipped.example', 'Active', 'Active', CURDATE() - INTERVAL 150 DAY, 150, 120, 1
UNION ALL SELECT 'addon', 2, 5, 'Backup', 'Suspended', 'Active', CURDATE() - INTERVAL 130 DAY, 130, 120, NULL
UNION ALL SELECT 'service', 2, 1, 'fixedlater.example', 'Suspended', 'Suspended', CURDATE() - INTERVAL 130 DAY, 130, 120, 0
UNION ALL SELECT 'service', 6, 2, 'justover.example', 'Suspended', 'Suspended', CURDATE() - INTERVAL 122 DAY, 122, 120, 0;
