-- Two or more client accounts with the same e-mail, ignoring capital letters and stray spaces.
-- WHMCS refuses a second account with the same address, so a row here usually comes from an import, the API or an
-- address edited by hand. Read only. Run on a copy of the database.
SELECT LOWER(TRIM(email)) AS mailbox, GROUP_CONCAT(id ORDER BY id) AS client_ids
FROM tblclients
GROUP BY mailbox
HAVING COUNT(*) > 1
ORDER BY mailbox;
