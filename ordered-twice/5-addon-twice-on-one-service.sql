-- The same add-on billed twice on one service. Add-ons typed in by hand (no predefined add-on) are compared by name.
-- Read only. Run on a copy of the database.
SELECT h.userid AS client_id, a.hostingid AS service_id, h.domain, COALESCE(MAX(p.name), MAX(a.name)) AS addon, COUNT(*) AS live_addons,
       SUM(a.recurring) AS billed_in_total, MAX(a.regdate) AS newest_since,
       GROUP_CONCAT(CONCAT('#', a.id, ' ', a.billingcycle, ' ', a.recurring, ' due ', a.nextduedate) ORDER BY a.id SEPARATOR ', ') AS addons
FROM tblhostingaddons a
JOIN tblhosting h ON h.id = a.hostingid
LEFT JOIN tbladdons p ON p.id = a.addonid
WHERE a.status IN ('Active', 'Suspended') AND a.recurring > 0 AND a.billingcycle NOT IN ('Free', 'Free Account', 'One Time')
GROUP BY h.userid, a.hostingid, h.domain, a.addonid, CASE WHEN a.addonid = 0 THEN a.name ELSE '' END
HAVING COUNT(*) > 1
ORDER BY newest_since DESC, service_id, addon;
