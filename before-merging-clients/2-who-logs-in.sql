-- Every login that reaches each of the two accounts. owner = 1 is the account owner; NULL means nobody can log in to that account.
-- The same e-mail on both means the client can already switch between them. Put your own two client IDs on the first line.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SET @keep = 101, @remove = 102;
SELECT IF(c.id = @keep, 'keep', 'remove') AS plan, c.id AS client_id, u.email AS login, uc.owner, uc.last_login
FROM tblclients c
LEFT JOIN tblusers_clients uc ON uc.client_id = c.id
LEFT JOIN tblusers u ON u.id = uc.auth_user_id
WHERE c.id IN (@keep, @remove)
ORDER BY c.id = @keep DESC, uc.owner DESC, u.email;
