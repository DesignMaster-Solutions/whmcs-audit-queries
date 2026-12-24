-- Products with Overages Billing on and a cost of 0.0000: WHMCS measures the extra usage and charges nothing for it.
-- A soft limit of 999999 or more is how WHMCS tells you to turn one of the two off, so that one is not listed.
-- Read only. Run on a copy of the database.
SELECT p.id AS product_id, p.name AS product, x.resource, x.soft_limit, x.price,
       (SELECT COUNT(*) FROM tblhosting h WHERE h.packageid = p.id AND h.domainstatus = 'Active') AS active_services
FROM tblproducts p
JOIN (
  SELECT id, 'disk' AS resource, overagesdisklimit AS soft_limit, overagesdiskprice AS price FROM tblproducts
  UNION ALL
  SELECT id, 'bandwidth', overagesbwlimit, overagesbwprice FROM tblproducts
) x ON x.id = p.id
WHERE p.overagesenabled LIKE '1%' AND x.price <= 0 AND x.soft_limit < 999999
ORDER BY active_services DESC, p.id, x.resource;
