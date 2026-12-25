SELECT 60 AS client_id, 'Blank GmbH' AS companyname, 'DE123456789' AS tax_id, 'DE' AS country, 1 AS contact_id, '' AS contact_company, '' AS contact_tax_id, 'DE' AS contact_country, 'contact has no Tax ID, contact has no company name' AS problem, CURDATE() - INTERVAL 10 DAY AS last_invoice
UNION ALL SELECT 61, 'Other GmbH', 'DE123456789', 'DE', 2, 'Other SAS', 'FR12345678901', 'FR', 'another Tax ID, another country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 68, 'Space GmbH', 'DE123456789', 'DE', 9, ' ', ' ', 'DE', 'contact has no Tax ID, contact has no company name', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 70, 'Limit GmbH', '123456789', 'DE', 70, 'Limit GmbH', '', 'DE', 'contact has no Tax ID', CURDATE() - INTERVAL 13 MONTH
UNION ALL SELECT 75, 'Twice GmbH', '123456789', 'DE', 75, 'Twice GmbH', '', 'DE', 'contact has no Tax ID', CURDATE() - INTERVAL 10 DAY;
