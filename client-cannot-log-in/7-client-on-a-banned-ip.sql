-- Bans still running that match the address a client's login last came from. A * in the ban covers a whole range.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT b.id AS ban_id, b.ip AS banned_ip, b.reason, b.expires, u.id AS user_id, u.email AS login_email, u.last_ip, u.last_login
FROM tblbannedips b
JOIN tblusers u ON u.last_ip <> '' AND u.last_ip LIKE REPLACE(b.ip, '*', '%')
WHERE b.expires > NOW()
  AND EXISTS (SELECT 1 FROM tblusers_clients uc JOIN tblclients c ON c.id = uc.client_id AND c.status <> 'Closed'
              WHERE uc.auth_user_id = u.id)
ORDER BY b.expires, b.id, u.id;
