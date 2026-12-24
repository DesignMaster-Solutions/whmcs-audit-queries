-- Spam Control entries that block the address of a client, a contact or a login user. Closed accounts are left out.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT s.id AS filter_id, s.content AS blocked_sender, MIN(k.client_id) AS client_id, COUNT(*) AS accounts
FROM tblticketspamfilters s
JOIN (SELECT id AS client_id, email FROM tblclients
      UNION SELECT userid, email FROM tblcontacts
      UNION SELECT uc.client_id, u.email FROM tblusers u JOIN tblusers_clients uc ON uc.auth_user_id = u.id) k ON k.email = TRIM(s.content)
JOIN tblclients c ON c.id = k.client_id AND c.status <> 'Closed'
WHERE s.type = 'sender' AND TRIM(s.content) <> ''
GROUP BY s.id, s.content
ORDER BY s.id;
