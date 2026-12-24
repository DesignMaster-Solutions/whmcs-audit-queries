SELECT 1 AS service_id, 11 AS client_id, 'nouser.test' AS domain, CURDATE() - INTERVAL 18 DAY AS nextduedate, 18 AS days_overdue, 5 AS suspend_days, 2 AS failures, CURDATE() - INTERVAL 1 DAY AS last_failure, 'Cannot perform action without accounts username' AS last_error
UNION ALL SELECT 3, 13, 'expired.test', CURDATE() - INTERVAL 8 DAY, 8, 5, NULL, NULL, NULL
UNION ALL SELECT 12, 12, 'silent.test', CURDATE() - INTERVAL 7 DAY, 7, 5, NULL, NULL, NULL;
