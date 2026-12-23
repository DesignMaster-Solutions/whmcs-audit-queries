SELECT 116 AS invoice_id, 13 AS service_id, 10 AS client_id, 'newclient.example' AS domain, 'Active' AS domainstatus, CURDATE() - INTERVAL 5 DAY AS duedate,
       5 AS days_overdue, '40.00' AS total, 'I-QQQ6' AS subscriptionid, NULL AS last_paypal_payment
UNION ALL SELECT 102, 7, 5, 'stopped.example', 'Suspended', CURDATE() - INTERVAL 4 DAY, 4, '40.00', 'S-EEE5', '2025-11-01';
