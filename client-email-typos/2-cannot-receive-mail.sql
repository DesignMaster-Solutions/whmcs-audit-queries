-- Client addresses no mail server can deliver to: empty, no dot after the @, a space, a comma or two dots in a row.
-- Needs MySQL 8 or MariaDB 10. Read only. Run on a copy of the database.
SELECT id, email, status
FROM tblclients
WHERE email NOT REGEXP '^[^@[:space:]]+@[^@[:space:]]+[.]([A-Za-z]{2,}|[Xx][Nn]--[A-Za-z0-9-]+)$'
   OR email LIKE '%..%' OR email LIKE '%,%' OR email LIKE '%@.%'
ORDER BY id;
