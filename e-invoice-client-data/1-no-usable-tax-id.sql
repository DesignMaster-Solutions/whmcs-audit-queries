-- Active clients you billed in the last 13 months whose Tax ID an e-invoice cannot use: companies with the field empty or invalid,
-- and anyone whose number was typed in a custom field, where e-invoicing does not look (custom_field shows it).
-- WHMCS asks for 5 to 20 characters: letters, digits, spaces and . / - only.
-- US companies are left out because there is no VAT there. To see them, delete AND c.country <> 'US'.
-- REGEXP_REPLACE needs MySQL 8 or MariaDB 10. Read only. Run on a copy of the database.
SELECT c.id AS client_id, c.companyname, c.country, c.tax_id,
       CASE WHEN TRIM(c.tax_id) = '' THEN 'empty'
            WHEN c.tax_id NOT REGEXP '[1-9]' THEN 'not a number'
            WHEN CHAR_LENGTH(TRIM(c.tax_id)) NOT BETWEEN 5 AND 20 THEN 'not 5 to 20 characters'
            ELSE 'character not allowed' END AS problem,
       f.custom_field, b.last_invoice
FROM tblclients c
JOIN (SELECT userid, MAX(date) AS last_invoice FROM tblinvoices
      WHERE status NOT IN ('Draft', 'Cancelled') AND subtotal > 0 AND date >= CURDATE() - INTERVAL 13 MONTH
      GROUP BY userid) b ON b.userid = c.id
LEFT JOIN (SELECT v.relid AS client_id, GROUP_CONCAT(d.fieldname, ': ', v.value ORDER BY d.id SEPARATOR ', ') AS custom_field
           FROM tblcustomfields d
           JOIN tblcustomfieldsvalues v ON v.fieldid = d.id
           WHERE d.type = 'client' AND CHAR_LENGTH(REGEXP_REPLACE(v.value, '[^0-9]', '')) >= 5
             AND CONCAT(' ', LOWER(d.fieldname), ' ') REGEXP '[^a-z](vat|tax|tva|btw|mva|moms|ust|steuer|iva|nif|cif|nip|siren|siret|cnpj|cpf|gst|abn|cuit|rfc|rut|nit|kvk)([^a-z]|id|no|nr|num)'
           GROUP BY v.relid) f ON f.client_id = c.id
WHERE c.status = 'Active'
  AND ((TRIM(c.companyname) <> '' AND c.country <> 'US') OR f.client_id IS NOT NULL)
  AND (TRIM(c.tax_id) NOT REGEXP '^[A-Za-z0-9 ./-]{5,20}$' OR c.tax_id NOT REGEXP '[1-9]')
ORDER BY f.client_id IS NULL, c.country, c.id;
