SELECT 9 AS client_id, 'Campo Ltda' AS companyname, 'BR' AS country, '' AS tax_id, 'empty' AS problem, 'CNPJ: 12.345.678/0001-90, VATNumber|Your VAT number: none yet: 98765' AS custom_field, CURDATE() - INTERVAL 10 DAY AS last_invoice
UNION ALL SELECT 10, '', 'ES', '', 'empty', 'VATNumber|Your VAT number: ESX1234567X', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 21, '', 'PT', '', 'empty', 'TVA: 10001, BTW nr: 10001, MVA: 10001, Moms: 10001, USt-IdNr: 10001, Steuernummer: 10001, P.IVA: 10001, NIF: 10001, CIF: 10001, NIP: 10001, SIREN: 10001, SIRET: 10001, CPF: 10001, GST: 10001, ABN: 10001, CUIT: 10001, RFC: 10001, RUT: 10001, NIT: 10001, KvK: 10001, VATid: 10001, VATno: 10001, VATnr: 10001', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 12, 'Field Inc', 'US', '', 'empty', 'EU Tax ID: 12-3456789', CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 4, 'Four SA', 'CH', '1234', 'not 5 to 20 characters', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 7, 'Twenty One SA', 'CH', '123456789012345678901', 'not 5 to 20 characters', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 20, 'Spaces SA', 'CH', ' 1234 ', 'not 5 to 20 characters', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 22, 'Space SA', 'CH', ' ', 'empty', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 1, 'Empty GmbH', 'DE', '', 'empty', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 2, 'Filler GmbH', 'DE', 'N/A - none', 'not a number', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 15, 'Edge GmbH', 'DE', '', 'empty', NULL, CURDATE() - INTERVAL 13 MONTH
UNION ALL SELECT 233, 'Short GmbH', 'DE', ' DE12 ', 'not 5 to 20 characters', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 234, 'Long GmbH', 'DE', 'DE1234567890123456789', 'not 5 to 20 characters', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 3, 'Zeros SA', 'FR', '000000000', 'not a number', NULL, CURDATE() - INTERVAL 10 DAY
UNION ALL SELECT 8, 'Note SRL', 'IT', 'IT12345678901 (old)', 'character not allowed', NULL, CURDATE() - INTERVAL 10 DAY;
