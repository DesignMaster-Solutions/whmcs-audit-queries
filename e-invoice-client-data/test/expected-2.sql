SELECT 203 AS client_id, 'Wrong AT' AS companyname, 'AT' AS country, 'u12345678' AS tax_id, 'no prefix, should be ATU12345678' AS problem, CURDATE() - INTERVAL 10 DAY AS last_invoice
UNION ALL SELECT 70, 'Limit GmbH', 'DE', '123456789', 'no prefix, should be DE123456789', CURDATE() - INTERVAL 13 MONTH
UNION ALL SELECT 75, 'Twice GmbH', 'DE', '123456789', 'no prefix, should be DE123456789', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 201, 'Wrong DE', 'DE', '123456789', 'no prefix, should be DE123456789', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 202, 'Wrong GR', 'GR', '123456789', 'no prefix, should be EL123456789', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 204, 'Wrong GB', 'GB', '123 4567 89', 'no prefix, should be GB123456789', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 265, 'Five RO', 'RO', '99999', 'no prefix, should be RO99999', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 241, 'Five AT', 'AT', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 211, 'Wrong BE', 'BE', 'BE123456789', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 242, 'Five BE', 'BE', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 243, 'Five BG', 'BG', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 244, 'Five CY', 'CY', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 215, 'Wrong CZ', 'CZ', 'CZ12345678901', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 245, 'Five CZ', 'CZ', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 213, 'Wrong DE', 'DE', '12/345/67890', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 235, 'Twenty GmbH', 'DE', 'DE123456789012345678', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 246, 'Five DE', 'DE', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 247, 'Five DK', 'DK', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 248, 'Five EE', 'EE', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 249, 'Five ES', 'ES', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 250, 'Five FI', 'FI', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 209, 'Wrong FR', 'FR', 'FR123456789', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 251, 'Five FR', 'FR', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 252, 'Five GB', 'GB', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 214, 'Wrong GR', 'GR', 'GR123456789', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 253, 'Five GR', 'GR', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 254, 'Five HR', 'HR', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 212, 'Wrong HU', 'HU', '12345678-1-42', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 255, 'Five HU', 'HU', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 256, 'Five IE', 'IE', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 257, 'Five IT', 'IT', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 258, 'Five LT', 'LT', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 259, 'Five LU', 'LU', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 260, 'Five LV', 'LV', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 261, 'Five MT', 'MT', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 210, 'Wrong NL', 'NL', 'NL1234567890', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 262, 'Five NL', 'NL', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 263, 'Five PL', 'PL', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 264, 'Five PT', 'PT', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 266, 'Five SE', 'SE', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 267, 'Five SI', 'SI', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 268, 'Five SK', 'SK', '99999', 'not a VAT number of this country', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 205, 'Wrong AT', 'AT', 'DE123456789', 'number from another country: DE', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 207, 'Wrong DE', 'DE', 'EL123456789', 'number from another country: EL', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 206, 'Wrong IE', 'IE', 'GB123456789', 'number from another country: GB', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 208, 'Wrong DE', 'DE', 'XI123456789', 'number from another country: XI', CURDATE() - INTERVAL 10 DAY;
