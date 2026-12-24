-- Logins that work and open no account at all, although their address is on a client's profile or contact.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT u.id AS user_id, u.email AS login_email, u.last_login, m.client_id, m.address_is_on
FROM tblusers u
JOIN (
  SELECT c.id AS client_id, TRIM(c.email) AS email, 'profile' AS address_is_on
  FROM tblclients c WHERE c.status <> 'Closed'
  UNION
  SELECT c.id, TRIM(k.email), 'contact'
  FROM tblcontacts k JOIN tblclients c ON c.id = k.userid AND c.status <> 'Closed'
  WHERE TRIM(k.email) <> TRIM(c.email)
) m ON m.email = u.email
WHERE NOT EXISTS (SELECT 1 FROM tblusers_clients uc JOIN tblclients c ON c.id = uc.client_id WHERE uc.auth_user_id = u.id)
ORDER BY m.address_is_on DESC, u.id, m.client_id;
