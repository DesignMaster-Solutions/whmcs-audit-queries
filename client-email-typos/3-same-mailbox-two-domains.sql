-- The same name before the @ and the same last name at two or more domains, one line per person. It catches a misspelled company domain
-- no typo list has, and the account the client opened again when the first one never got mail. A changed job or provider shows here too.
-- Read only. Run on a copy of the database.
SELECT SUBSTRING_INDEX(LOWER(TRIM(email)), '@', 1) AS mailbox, LOWER(TRIM(lastname)) AS last_name, COUNT(*) AS accounts,
       GROUP_CONCAT(CONCAT(id, ' ', TRIM(email), ' ', status) ORDER BY id SEPARATOR ' | ') AS clients
FROM tblclients
WHERE TRIM(lastname) <> '' AND email LIKE '%@%'
GROUP BY SUBSTRING_INDEX(LOWER(TRIM(email)), '@', 1), LOWER(TRIM(lastname))
HAVING COUNT(DISTINCT SUBSTRING_INDEX(LOWER(TRIM(email)), '@', -1)) > 1
ORDER BY MIN(id);
