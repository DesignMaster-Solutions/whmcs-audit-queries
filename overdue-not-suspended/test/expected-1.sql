SELECT 5 AS service_id, 15 AS client_id, 'viplate.test' AS domain, '50.00' AS amount, 'Monthly' AS billingcycle, CURDATE() - INTERVAL 40 DAY AS nextduedate, 40 AS days_overdue
UNION ALL SELECT 7, 17, 'extra.test', '20.00', 'Monthly', CURDATE() - INTERVAL 20 DAY, 20
UNION ALL SELECT 1, 11, 'nouser.test', '10.00', 'Monthly', CURDATE() - INTERVAL 18 DAY, 18
UNION ALL SELECT 6, 16, 'faraway.test', '50.00', 'Annually', CURDATE() - INTERVAL 10 DAY, 10
UNION ALL SELECT 11, 21, 'lastday.test', '20.00', 'Monthly', CURDATE() - INTERVAL 9 DAY, 9
UNION ALL SELECT 3, 13, 'expired.test', '10.00', 'Monthly', CURDATE() - INTERVAL 8 DAY, 8;
