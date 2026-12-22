SELECT 1 AS id, 3 AS userid, 5 AS hostingid, 'done.example' AS domain, 'Cancelled' AS service_status, 'Daily Backup' AS addon, CURDATE() + INTERVAL 100 DAY AS nextduedate, 'Annually' AS billingcycle, 24.00 AS recurring
UNION ALL SELECT 5, 6, 12, 'fraud.example', 'Fraud', 'Setup help', CURDATE() - INTERVAL 5 DAY, 'Monthly', 5.00;
