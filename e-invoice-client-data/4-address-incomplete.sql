-- Active clients billed in the last 13 months with no name, street, city or country, or with a filler such as "-" or "n/a" in its place.
-- An e-invoice with no buyer country is refused (rule BR-11). The postcode is only checked for EU and UK clients: some countries have none.
-- Read only. Run on a copy of the database.
SELECT c.id AS client_id, TRIM(CONCAT(c.firstname, ' ', c.lastname)) AS name, c.companyname, c.country,
       CONCAT_WS(', ',
         IF(CONCAT(c.firstname, c.lastname, c.companyname) REGEXP '^[ .-]*$', 'name', NULL),
         IF(LOWER(TRIM(c.address1)) IN ('', '.', '-', '--', 'x', 'xx', 'xxx', 'n/a', 'na', 'none', 'test', '0'), 'address', NULL),
         IF(LOWER(TRIM(c.city)) IN ('', '.', '-', '--', 'x', 'xx', 'xxx', 'n/a', 'na', 'none', 'test', '0'), 'city', NULL),
         IF(c.country IN ('AT', 'BE', 'BG', 'CY', 'CZ', 'DE', 'DK', 'EE', 'ES', 'FI', 'FR', 'GB', 'GR', 'HR', 'HU', 'IE', 'IT', 'LT', 'LU', 'LV', 'MT', 'NL', 'PL', 'PT', 'RO', 'SE', 'SI', 'SK')
            AND (c.postcode NOT REGEXP '[1-9]' OR CHAR_LENGTH(TRIM(c.postcode)) < 4), 'postcode', NULL),
         IF(c.country NOT REGEXP '^[A-Z]{2}$', 'country', NULL)) AS missing,
       b.last_invoice
FROM tblclients c
JOIN (SELECT userid, MAX(date) AS last_invoice FROM tblinvoices
      WHERE status NOT IN ('Draft', 'Cancelled') AND subtotal > 0 AND date >= CURDATE() - INTERVAL 13 MONTH
      GROUP BY userid) b ON b.userid = c.id
WHERE c.status = 'Active'
HAVING missing <> ''
ORDER BY c.country, c.id;
