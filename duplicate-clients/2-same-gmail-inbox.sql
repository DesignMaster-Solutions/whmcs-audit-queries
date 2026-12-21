-- One Gmail inbox behind several accounts: Gmail ignores dots and anything after a +, so j.doe+host@gmail.com and
-- jdoe@gmail.com reach the same person. Listed only when two accounts carry the same first and last name. A group
-- with a new name on each account is a signup bot, not a client to merge: see ../fake-signups. Read only.
SELECT REPLACE(SUBSTRING_INDEX(SUBSTRING_INDEX(LOWER(TRIM(email)), '@', 1), '+', 1), '.', '') AS inbox,
       GROUP_CONCAT(id ORDER BY id) AS client_ids
FROM tblclients
WHERE LOWER(TRIM(email)) LIKE '%@gmail.com'
GROUP BY inbox
HAVING COUNT(*) > 1 AND COUNT(DISTINCT LOWER(TRIM(firstname)), LOWER(TRIM(lastname))) < COUNT(*)
ORDER BY inbox;
