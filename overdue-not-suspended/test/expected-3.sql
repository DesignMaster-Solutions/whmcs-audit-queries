SELECT 5 AS service_id, 15 AS client_id, 'viplate.test' AS domain, '50.00' AS amount, 'Monthly' AS billingcycle, CURDATE() - INTERVAL 40 DAY AS nextduedate, NULL AS do_not_suspend_until, 40 AS days_overdue
UNION ALL SELECT 6, 16, 'faraway.test', '50.00', 'Annually', CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 91 DAY, 10
UNION ALL SELECT 4, 14, 'vip.test', '350.00', 'Monthly', CURDATE(), NULL, NULL
UNION ALL SELECT 10, 20, 'nodate.test', '30.00', 'Monthly', '0000-00-00', NULL, NULL;
