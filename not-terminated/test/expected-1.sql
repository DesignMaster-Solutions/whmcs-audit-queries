-- Expected rows; dates move with the clock.
SELECT 'service' AS kind, 1 AS item_id, 1 AS client_id, 'neverleaves.example' AS name, 'Suspended' AS status, CURDATE() - INTERVAL 200 DAY AS nextduedate, 2 AS failures, '2026-01-03 09:00:00' AS last_failure, 'Login attempt failed' AS last_error
UNION ALL SELECT 'addon', 1, 5, 'SSL certificate', 'Active', CURDATE() - INTERVAL 900 DAY, 1, '2026-01-03 09:00:01', 'Order has already expired.';
