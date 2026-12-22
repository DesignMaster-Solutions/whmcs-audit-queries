-- Expected rows; dates move with the clock.
SELECT 'service' AS kind, 10 AS item_id, 3 AS client_id, 'stillonserver.example' AS name, 'Cancelled' AS status, CURDATE() - INTERVAL 150 DAY AS nextduedate, 1 AS failures, '2026-01-09 09:00:00' AS last_failure, 'Access denied' AS last_error
UNION ALL SELECT 'addon', 4, 5, 'SSL certificate', 'Cancelled', CURDATE() - INTERVAL 500 DAY, 1, '2026-01-06 09:00:00', 'Not supported';
