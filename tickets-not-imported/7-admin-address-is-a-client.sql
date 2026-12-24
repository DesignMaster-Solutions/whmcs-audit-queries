-- Active admins whose e-mail is also a client, a contact or a login user. WHMCS takes mail from an admin address as a reply
-- to an existing ticket, so that person cannot open a ticket by e-mail. Closed accounts are left out.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT a.id AS admin_id, a.username, a.email, MIN(k.client_id) AS client_id, COUNT(*) AS accounts
FROM tbladmins a
JOIN (SELECT id AS client_id, email FROM tblclients
      UNION SELECT userid, email FROM tblcontacts
      UNION SELECT uc.client_id, u.email FROM tblusers u JOIN tblusers_clients uc ON uc.auth_user_id = u.id) k ON k.email = a.email
JOIN tblclients c ON c.id = k.client_id AND c.status <> 'Closed'
WHERE a.disabled = 0 AND a.email <> ''
GROUP BY a.id, a.username, a.email
ORDER BY a.id;
