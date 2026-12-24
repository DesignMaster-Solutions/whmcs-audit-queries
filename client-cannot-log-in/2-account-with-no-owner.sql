-- Client accounts with no owner, or whose owner login was deleted. other_logins = people who can still get in without being the owner.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT c.id AS client_id, c.status, c.email AS profile_email,
       (SELECT COUNT(*) FROM tblusers_clients uc JOIN tblusers u ON u.id = uc.auth_user_id WHERE uc.client_id = c.id) AS other_logins,
       (SELECT COUNT(*) FROM tblhosting h WHERE h.userid = c.id AND h.domainstatus = 'Active') AS active_services
FROM tblclients c
WHERE c.status <> 'Closed'
  AND NOT EXISTS (SELECT 1 FROM tblusers_clients uc JOIN tblusers u ON u.id = uc.auth_user_id
                  WHERE uc.client_id = c.id AND uc.owner = 1)
ORDER BY active_services DESC, c.id;
