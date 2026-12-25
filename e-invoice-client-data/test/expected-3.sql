SELECT 31 AS client_id, 'Leo Sample' AS name, '' AS companyname, 'DE' AS country, 'pending' AS tax_id, '600.00' AS billed_without_tax, 'EUR' AS currency, CURDATE() - INTERVAL 10 DAY AS last_invoice
UNION ALL SELECT 30, 'Eva Sample', '', 'DE', '', '150.00', 'EUR', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 29, 'Ana Sample', '', 'DE', '123456789012345678901', '100.00', 'EUR', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 37, 'Ana Sample', '', 'DE', ' 1234 ', '100.00', 'EUR', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 32, 'Mia Sample', '', 'US', '', '100.00', 'USD', CURDATE() - INTERVAL 10 DAY;
