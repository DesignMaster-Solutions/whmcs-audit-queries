SELECT 5 AS client_id, 'late@five.example' AS invited_email, (SELECT created_at FROM tbluser_invites WHERE id = 2) AS last_invited, 2 AS invitations
UNION ALL SELECT 5, 'old@one.example', (SELECT created_at FROM tbluser_invites WHERE id = 9), 1;
