-- Products still open for orders where WHMCS has no enabled server to put the next one on.
-- With a server group, the group needs an enabled server of the product's module. Without one, the module needs a default server (the asterisk in the server list).
-- Read only. Run on a copy of the database.
SELECT p.id AS product_id, p.name AS product, p.servertype AS module, p.hidden, p.autosetup,
       CASE WHEN p.servergroup = 0 THEN 'no enabled default server for this module'
            WHEN g.id IS NULL THEN CONCAT('server group ', p.servergroup, ' was deleted')
            ELSE CONCAT('no enabled server of this module in group ', g.name) END AS problem
FROM tblproducts p
LEFT JOIN tblservergroups g ON g.id = p.servergroup
WHERE p.retired = 0 AND p.servertype <> ''
  AND (p.servergroup > 0 OR EXISTS (SELECT 1 FROM tblservers t WHERE t.type = p.servertype))
  AND NOT EXISTS (
    SELECT 1 FROM tblservers s
    LEFT JOIN tblservergroupsrel r ON r.serverid = s.id AND r.groupid = g.id
    WHERE s.type = p.servertype AND s.disabled = 0
      AND ((p.servergroup = 0 AND s.active = 1) OR r.id IS NOT NULL)
  )
ORDER BY p.hidden, p.id;
