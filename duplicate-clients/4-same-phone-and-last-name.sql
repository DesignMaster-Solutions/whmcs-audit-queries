-- Same phone and last name. Compares the last 10 digits, so +1.508 555 0101 and (508) 555-0101 match.
-- Numbers with fewer than 8 digits are left out. Read only. Run on a copy of the database.
SELECT RIGHT(REGEXP_REPLACE(phonenumber, '[^0-9]', ''), 10) AS phone, LOWER(TRIM(lastname)) AS surname,
       GROUP_CONCAT(id ORDER BY id) AS client_ids
FROM tblclients
GROUP BY phone, surname
HAVING CHAR_LENGTH(phone) >= 8 AND COUNT(*) > 1
ORDER BY phone, surname;
