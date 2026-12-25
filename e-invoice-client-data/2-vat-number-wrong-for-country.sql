-- Active companies in the EU or the UK, billed in the last 13 months, whose Tax ID is not a VAT number of their country:
-- the country prefix is missing (e-invoice rule BR-CO-09 refuses that), the number is from another country, or the format is wrong.
-- Formats: the VIES table, https://ec.europa.eu/taxation_customs/vies/#/faq (Q11). The UK uses the Northern Ireland format there.
-- It checks how the number is written, not whether it is registered. Empty and unusable Tax IDs are in query 1.
-- REGEXP_REPLACE needs MySQL 8 or MariaDB 10. Read only. Run on a copy of the database.
SELECT n.client_id, n.companyname, n.country, n.tax_id,
       CASE WHEN LEFT(n.num, 2) <> n.prefix AND CONVERT(CONCAT(n.country, ':', n.prefix, n.num) USING utf8mb4) COLLATE utf8mb4_unicode_ci REGEXP r.formats
              THEN CONCAT('no prefix, should be ', n.prefix, n.num)
            WHEN CONVERT(CONCAT(LEFT(n.num, 2), ':', n.num) USING utf8mb4) COLLATE utf8mb4_unicode_ci REGEXP r.formats
              THEN CONCAT('number from another country: ', LEFT(n.num, 2))
            ELSE 'not a VAT number of this country' END AS problem,
       n.last_invoice
FROM (
  SELECT c.id AS client_id, c.companyname, c.country, c.tax_id, b.last_invoice,
         IF(c.country = 'GR', 'EL', c.country) AS prefix, REGEXP_REPLACE(UPPER(c.tax_id), '[^A-Z0-9]', '') AS num
  FROM tblclients c
  JOIN (SELECT userid, MAX(date) AS last_invoice FROM tblinvoices
        WHERE status NOT IN ('Draft', 'Cancelled') AND subtotal > 0 AND date >= CURDATE() - INTERVAL 13 MONTH
        GROUP BY userid) b ON b.userid = c.id
  WHERE c.status = 'Active' AND TRIM(c.companyname) <> ''
    AND c.country IN ('AT', 'BE', 'BG', 'CY', 'CZ', 'DE', 'DK', 'EE', 'ES', 'FI', 'FR', 'GB', 'GR', 'HR', 'HU', 'IE', 'IT', 'LT', 'LU', 'LV', 'MT', 'NL', 'PL', 'PT', 'RO', 'SE', 'SI', 'SK')
    AND TRIM(c.tax_id) REGEXP '^[A-Za-z0-9 ./-]{5,20}$' AND c.tax_id REGEXP '[1-9]'
) n
CROSS JOIN (SELECT CONCAT('^(AT:ATU[A-Z0-9]{8}|BE:BE[01][0-9]{9}|BG:BG[0-9]{9,10}|CY:CY[0-9]{8}[A-Z]|CZ:CZ[0-9]{8,10}|DE:DE[0-9]{9}|DK:DK[0-9]{8}|EE:EE[0-9]{9}|',
  'ES:ES[A-Z0-9][0-9]{7}[A-Z0-9]|FI:FI[0-9]{8}|FR:FR[A-Z0-9]{2}[0-9]{9}|(GR|EL):EL[0-9]{9}|HR:HR[0-9]{11}|HU:HU[0-9]{8}|IE:IE([0-9][A-Z0-9][0-9]{5}[A-Z]|[0-9]{7}[A-Z]{2})|',
  'IT:IT[0-9]{11}|LT:LT([0-9]{9}|[0-9]{12})|LU:LU[0-9]{8}|LV:LV[0-9]{11}|MT:MT[0-9]{8}|NL:NL[A-Z0-9]{12}|PL:PL[0-9]{10}|PT:PT[0-9]{9}|RO:RO[0-9]{2,10}|SE:SE[0-9]{12}|',
  'SI:SI[0-9]{8}|SK:SK[0-9]{10}|(GB|XI):(GB|XI)([0-9]{9}|[0-9]{12}|(GD|HA)[0-9]{3}))$') AS formats) r
WHERE CONVERT(CONCAT(n.country, ':', n.num) USING utf8mb4) COLLATE utf8mb4_unicode_ci NOT REGEXP r.formats
ORDER BY problem, n.country, n.client_id;
