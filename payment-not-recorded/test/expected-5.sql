SELECT 'oldpay' AS gateway, CAST(CURDATE() - INTERVAL 31 DAY AS DATETIME) AS last_payment, 5 AS payments_before, 2 AS overdue_invoices, CURDATE() - INTERVAL 30 DAY AS oldest_due
UNION ALL SELECT 'secondpay', CAST(CURDATE() - INTERVAL 31 DAY AS DATETIME), 5, 1, CURDATE() - INTERVAL 2 DAY;
