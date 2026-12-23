SELECT 3 AS pending_id, CURDATE() - INTERVAL 2 DAY AS clearingdate, '8.00' AS amount, 5 AS affiliate_id, 112 AS referral_id,
       12 AS service_id, 'cronstopped.example' AS domain, 'Active' AS service_status, 'past the clearing date' AS reason
UNION ALL SELECT 2, CURDATE() + INTERVAL 5 DAY, '7.00', 5, 111, 11, 'suspended.example', 'Suspended', 'service not active'
UNION ALL SELECT 7, CURDATE() + INTERVAL 6 DAY, '1.00', NULL, 999, NULL, NULL, NULL, 'service or referral deleted'
UNION ALL SELECT 8, CURDATE() + INTERVAL 6 DAY, '1.00', NULL, 999, NULL, NULL, NULL, 'service or referral deleted'
UNION ALL SELECT 6, CURDATE() + INTERVAL 8 DAY, '8.00', 5, 123, 999, NULL, NULL, 'service or referral deleted';
