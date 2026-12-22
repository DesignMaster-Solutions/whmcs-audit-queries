-- Expected rows; dates move with the clock.
SELECT 1 AS service_id, 1 AS client_id, 'neverleaves.example' AS domain, 7 AS server_id, CURDATE() - INTERVAL 200 DAY AS nextduedate, 200 AS days_overdue, 'Overdue on Payment' AS suspendreason
UNION ALL SELECT 2, 1, 'fixedlater.example', 7, CURDATE() - INTERVAL 130 DAY, 130, 'Overdue on Payment'
UNION ALL SELECT 6, 2, 'justover.example', 7, CURDATE() - INTERVAL 122 DAY, 122, 'Overdue on Payment'
UNION ALL SELECT 5, 2, 'today.example', 7, CURDATE() - INTERVAL 121 DAY, 121, 'Overdue on Payment';
