-- Logins with an empty password. The user cannot log in, and Login as Owner in the admin area answers "Access Denied".
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT u.id AS user_id, u.email AS login_email, uc.client_id, uc.owner, u.created_at
FROM tblusers u
JOIN tblusers_clients uc ON uc.auth_user_id = u.id
JOIN tblclients c ON c.id = uc.client_id AND c.status <> 'Closed'
WHERE u.password = ''
ORDER BY uc.owner DESC, u.id, uc.client_id;
