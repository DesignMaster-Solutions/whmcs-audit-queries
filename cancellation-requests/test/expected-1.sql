SELECT 1 AS id, 1 AS userid, 'endpassed.example' AS domain, 'Active' AS domainstatus, 'End of Billing Period' AS type, CURDATE() - INTERVAL 50 DAY AS requested, CURDATE() - INTERVAL 40 DAY AS should_have_ended, 'Monthly' AS billingcycle, 10.00 AS amount
UNION ALL SELECT 7, 4, 'lateask.example', 'Active', 'End of Billing Period', CURDATE() - INTERVAL 10 DAY, CURDATE() - INTERVAL 10 DAY, 'Monthly', 12.00
UNION ALL SELECT 3, 2, 'immediate.example', 'Suspended', 'Immediate', CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY, 'Annually', 90.00;
