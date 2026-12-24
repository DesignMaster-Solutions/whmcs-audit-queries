SET @d = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-10') AS DATE);
SELECT 76 AS service_id, 86 AS client_id, 'threey.test' AS domain, '300.00' AS amount, 'Triennially' AS billingcycle, @d - INTERVAL 37 MONTH AS regdate, CURDATE() + INTERVAL 9 DAY AS nextduedate, NULL AS invoices
UNION ALL SELECT 75, 85, 'twoy.test', '200.00', 'Biennially', @d - INTERVAL 25 MONTH, CURDATE() + INTERVAL 9 DAY, NULL
UNION ALL SELECT 72, 82, 'noinvoice.test', '100.00', 'Annually', @d - INTERVAL 14 MONTH, CURDATE() + INTERVAL 9 DAY, NULL
UNION ALL SELECT 74, 84, 'halfyear.test', '60.00', 'Semi-Annually', @d - INTERVAL 6 MONTH - INTERVAL 10 DAY, CURDATE() + INTERVAL 9 DAY, NULL
UNION ALL SELECT 71, 81, 'neverpaid.test', '10.00', 'Monthly', @d - INTERVAL 6 MONTH, CURDATE(), 'Cancelled, Unpaid'
UNION ALL SELECT 73, 83, 'quarternew.test', '30.00', 'Quarterly', @d - INTERVAL 4 MONTH, CURDATE() + INTERVAL 9 DAY, NULL;
