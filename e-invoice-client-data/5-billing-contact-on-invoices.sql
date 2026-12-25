-- Active clients billed in the last 13 months with a Billing Contact set. WHMCS prints the contact's details on their invoices, not the profile's.
-- Lists the ones where that loses or changes something: no Tax ID or company name on the contact, another Tax ID, another country.
-- REGEXP_REPLACE needs MySQL 8 or MariaDB 10. Read only. Run on a copy of the database.
SELECT c.id AS client_id, c.companyname, c.tax_id, c.country,
       k.id AS contact_id, k.companyname AS contact_company, k.tax_id AS contact_tax_id, k.country AS contact_country,
       CONCAT_WS(', ',
         IF(TRIM(k.tax_id) = '' AND TRIM(c.tax_id) <> '', 'contact has no Tax ID', NULL),
         IF(TRIM(k.tax_id) <> '' AND TRIM(c.tax_id) <> '' AND REGEXP_REPLACE(UPPER(k.tax_id), '[^A-Z0-9]', '') <> REGEXP_REPLACE(UPPER(c.tax_id), '[^A-Z0-9]', ''), 'another Tax ID', NULL),
         IF(TRIM(k.companyname) = '' AND TRIM(c.companyname) <> '', 'contact has no company name', NULL),
         IF(k.country <> c.country, 'another country', NULL)) AS problem,
       b.last_invoice
FROM tblclients c
JOIN tblcontacts k ON k.id = c.billingcid AND k.userid = c.id
JOIN (SELECT userid, MAX(date) AS last_invoice FROM tblinvoices
      WHERE status NOT IN ('Draft', 'Cancelled') AND subtotal > 0 AND date >= CURDATE() - INTERVAL 13 MONTH
      GROUP BY userid) b ON b.userid = c.id
WHERE c.status = 'Active'
HAVING problem <> ''
ORDER BY c.id;
