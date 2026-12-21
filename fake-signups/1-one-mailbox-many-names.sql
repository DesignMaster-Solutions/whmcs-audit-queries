-- One mailbox behind several client accounts, each with a different name: how signup bots and card testers look.
-- Ignores the +tag on any provider and the dots on Gmail. Listed when at least one account uses a +tag and no two share
-- a last name, or when every account uses a +tag and no two share a first name (a bot reuses a surname now and then).
-- Read only. Run on a copy of the database.
SELECT CONCAT(IF(SUBSTRING_INDEX(LOWER(TRIM(email)), '@', -1) = 'gmail.com',
                 REPLACE(SUBSTRING_INDEX(SUBSTRING_INDEX(LOWER(TRIM(email)), '@', 1), '+', 1), '.', ''),
                 SUBSTRING_INDEX(SUBSTRING_INDEX(LOWER(TRIM(email)), '@', 1), '+', 1)),
              '@', SUBSTRING_INDEX(LOWER(TRIM(email)), '@', -1)) AS mailbox,
       COUNT(*) AS accounts, GROUP_CONCAT(id ORDER BY id) AS client_ids
FROM tblclients
GROUP BY mailbox
HAVING COUNT(*) > 1 AND SUM(email LIKE '%+%') > 0
   AND (COUNT(DISTINCT LOWER(TRIM(lastname))) = COUNT(*)
        OR (SUM(email LIKE '%+%') = COUNT(*)
            AND COUNT(DISTINCT LOWER(TRIM(firstname))) = COUNT(*)))
ORDER BY accounts DESC, mailbox;
