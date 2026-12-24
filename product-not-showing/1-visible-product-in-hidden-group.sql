-- Products that are not hidden themselves but sit in a hidden product group, so the store menu never leads to them.
-- active_services = how many clients have it now.
-- Read only. Run on a copy of the database.
SELECT p.id, p.name, g.id AS group_id, g.name AS hidden_group,
  (SELECT COUNT(*) FROM tblhosting h WHERE h.packageid = p.id AND h.domainstatus = 'Active') AS active_services
FROM tblproducts p
JOIN tblproductgroups g ON g.id = p.gid
WHERE g.hidden = 1 AND p.hidden = 0 AND p.retired = 0
ORDER BY active_services DESC, g.name, p.name, p.id;
