-- Add-ons still Active after their service was deleted. The cron never bills them and the admin lists add-ons under
-- their service, so nobody sees them. client_deleted = 1 means the client is gone too.
-- Read only. Run on a copy of the database.
SELECT a.id, a.userid, a.hostingid, COALESCE(NULLIF(a.name, ''), ad.name) AS addon,
       a.nextduedate, a.recurring, c.id IS NULL AS client_deleted
FROM tblhostingaddons a
LEFT JOIN tbladdons ad ON ad.id = a.addonid
LEFT JOIN tblclients c ON c.id = a.userid
WHERE a.status = 'Active'
  AND NOT EXISTS (SELECT 1 FROM tblhosting h WHERE h.id = a.hostingid)
ORDER BY a.id;
