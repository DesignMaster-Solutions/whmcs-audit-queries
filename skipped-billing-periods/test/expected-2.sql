SET @d = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-10') AS DATE);
SELECT 31 AS service_id, 41 AS client_id, 'gap.test' AS domain, 'Active' AS status, 3 AS cycle_months, @d - INTERVAL 9 MONTH AS last_period_before, @d - INTERVAL 3 MONTH AS next_period_billed, 1 AS periods_missing, '60.00' AS amount_not_billed, 0 AS paid_custom_lines
UNION ALL SELECT 32, 42, 'gappaid.test', 'Suspended', 1, @d - INTERVAL 6 MONTH, @d - INTERVAL 3 MONTH, 2, '20.00', 1
UNION ALL SELECT 40, 140, 'weekshort.test', 'Active', 1, @d - INTERVAL 5 MONTH, @d - INTERVAL 3 MONTH - INTERVAL 7 DAY, 1, '14.00', 0
UNION ALL SELECT 43, 143, 'sixgap.test', 'Active', 6, @d - INTERVAL 18 MONTH, @d - INTERVAL 6 MONTH, 1, '10.00', 0
UNION ALL SELECT 44, 144, 'yeargap.test', 'Active', 12, @d - INTERVAL 36 MONTH, @d - INTERVAL 12 MONTH, 1, '10.00', 0
UNION ALL SELECT 46, 146, 'threeygap.test', 'Active', 36, @d - INTERVAL 84 MONTH, @d - INTERVAL 12 MONTH, 1, '10.00', 0
UNION ALL SELECT 45, 145, 'twoygap.test', 'Active', 24, @d - INTERVAL 71 MONTH, @d - INTERVAL 23 MONTH, 1, '10.00', 0
UNION ALL SELECT 33, 43, '', 'Active', 1, CURDATE() - INTERVAL 2 YEAR - INTERVAL 2 MONTH, CURDATE() - INTERVAL 2 YEAR, 1, '10.00', 0;
