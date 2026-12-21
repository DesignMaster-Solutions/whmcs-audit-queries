-- Two or more accounts with the same tax ID, ignoring dots, dashes, slashes and spaces.
-- REGEXP_REPLACE needs MySQL 8 or MariaDB 10. Read only. Run on a copy of the database.
SELECT REGEXP_REPLACE(UPPER(tax_id), '[^A-Z0-9]', '') AS tax,
       GROUP_CONCAT(id ORDER BY id) AS client_ids
FROM tblclients
GROUP BY tax
HAVING tax <> '' AND COUNT(*) > 1
ORDER BY tax;
