-- Contacts that had their own login (sub-account) before WHMCS 8 and cannot open the client's account today.
-- user_id = the address does have a login, only not linked to this client.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT k.id AS contact_id, k.userid AS client_id, k.email AS contact_email, u.id AS user_id
FROM tblcontacts k
JOIN tblclients c ON c.id = k.userid AND c.status <> 'Closed'
LEFT JOIN tblusers u ON u.email = TRIM(k.email)
WHERE k.subaccount = 1
  AND NOT EXISTS (SELECT 1 FROM tblusers_clients uc WHERE uc.client_id = k.userid AND uc.auth_user_id = u.id)
ORDER BY k.userid, k.id;
