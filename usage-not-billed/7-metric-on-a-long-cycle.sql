-- Services with metric billing on that do not renew monthly. WHMCS adds the usage to the renewal invoice, so it waits a year here,
-- and never comes on a free or one-time service.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, p.name AS product, h.billingcycle,
       CASE WHEN h.billingcycle NOT IN ('Free Account', 'One Time') AND h.nextduedate > '1000-01-01' THEN h.nextduedate END AS usage_billed_on,
       (SELECT GROUP_CONCAT(m.metric ORDER BY m.metric SEPARATOR ', ') FROM tblusage_items m
        WHERE m.rel_id = p.id AND m.rel_type NOT LIKE '%Addon%' AND m.is_hidden = 0 AND m.deleted_at IS NULL) AS metrics
FROM tblhosting h
JOIN tblproducts p ON p.id = h.packageid
WHERE h.domainstatus = 'Active' AND h.billingcycle <> 'Monthly'
  AND EXISTS (SELECT 1 FROM tblusage_items m WHERE m.rel_id = p.id AND m.rel_type NOT LIKE '%Addon%'
              AND m.is_hidden = 0 AND m.deleted_at IS NULL)
ORDER BY usage_billed_on IS NOT NULL, usage_billed_on DESC, h.id;
