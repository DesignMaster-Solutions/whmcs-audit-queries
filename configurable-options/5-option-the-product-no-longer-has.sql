-- Live services that still store an option their product no longer offers: the choice or the option was deleted, or its group is not assigned to the product.
-- Common after the service was moved to another product. Check these before you recalculate the recurring amount.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, p.name AS product, h.billingcycle, h.amount AS billed_now,
       COALESCE(o.optionname, CONCAT('deleted (ID ', x.configid, ')')) AS option_name, COALESCE(v.optionname, CONCAT('deleted (ID ', x.optionid, ')')) AS choice, x.qty,
       CASE WHEN o.id IS NULL THEN 'option deleted' WHEN v.id IS NULL THEN 'choice deleted' ELSE 'group not assigned to this product' END AS problem
FROM tblhostingconfigoptions x
JOIN tblhosting h ON h.id = x.relid
JOIN tblproducts p ON p.id = h.packageid
LEFT JOIN tblproductconfigoptions o ON o.id = x.configid
LEFT JOIN tblproductconfigoptionssub v ON v.id = x.optionid AND v.configid = x.configid
WHERE h.domainstatus IN ('Active', 'Suspended')
  AND (o.id IS NULL OR o.optiontype IN (1, 2) OR x.qty > 0)
  AND (v.id IS NULL OR NOT EXISTS (SELECT 1 FROM tblproductconfiglinks l WHERE l.gid = o.gid AND l.pid = h.packageid))
ORDER BY problem, h.id, x.id;
