SELECT 8 AS service_id, 18 AS client_id, 'today.test' AS domain, CURDATE() - INTERVAL 6 DAY AS nextduedate, 6 AS days_overdue, CURDATE() AS do_not_suspend_until
UNION ALL SELECT 11, 21, 'lastday.test', CURDATE() - INTERVAL 9 DAY, 9, CURDATE()
UNION ALL SELECT 7, 17, 'extra.test', CURDATE() - INTERVAL 20 DAY, 20, CURDATE() + INTERVAL 90 DAY;
