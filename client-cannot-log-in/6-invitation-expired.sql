-- People invited to a client account who never got in: the invitation is more than 7 days old, and WHMCS no longer accepts it.
-- Needs WHMCS 8 or newer (tbluser_invites). Read only. Run on a copy of the database.
SELECT i.client_id, i.email AS invited_email, MAX(i.created_at) AS last_invited, COUNT(*) AS invitations
FROM tbluser_invites i
JOIN tblclients c ON c.id = i.client_id AND c.status <> 'Closed'
WHERE i.deleted_at IS NULL
  AND NOT EXISTS (SELECT 1 FROM tblusers_clients uc JOIN tblusers u ON u.id = uc.auth_user_id
                  WHERE uc.client_id = i.client_id AND u.email = i.email)
GROUP BY i.client_id, i.email
HAVING MAX(i.accepted_at) IS NULL AND MAX(i.created_at) < NOW() - INTERVAL 7 DAY
ORDER BY last_invited DESC, i.client_id, i.email;
