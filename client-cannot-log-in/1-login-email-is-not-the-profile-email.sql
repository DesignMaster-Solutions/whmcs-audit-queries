-- Clients whose owner logs in with a different address from the one on the client's Profile tab.
-- other_user_id = another login already uses the profile address: a password reset asked for that address opens the other login.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT c.id AS client_id, c.status, c.email AS profile_email, u.id AS user_id, u.email AS login_email, u.last_login,
       o.id AS other_user_id,
       (SELECT COUNT(*) FROM tblhosting h WHERE h.userid = c.id AND h.domainstatus = 'Active') AS active_services
FROM tblclients c
JOIN tblusers_clients uc ON uc.client_id = c.id AND uc.owner = 1
JOIN tblusers u ON u.id = uc.auth_user_id
LEFT JOIN tblusers o ON o.email = TRIM(c.email)
WHERE c.status <> 'Closed' AND TRIM(c.email) <> u.email
ORDER BY other_user_id IS NULL, active_services DESC, c.id;
