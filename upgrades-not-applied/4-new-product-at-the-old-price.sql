-- The service moved to the new product and still renews at exactly the price of the product it left. Upgrades lose money, downgrades overcharge.
-- Read only. Run on a copy of the database.
SELECT z.upgrade_id, z.service_id, z.client_id, z.domain, z.ordered_on, z.old_product, z.new_product, z.billingcycle, z.currency,
       z.renews_at, z.new_price * z.units AS new_product_price, z.nextduedate
FROM (
  SELECT u.id AS upgrade_id, h.id AS service_id, h.userid AS client_id, h.domain, u.date AS ordered_on, po.name AS old_product, pn.name AS new_product,
         h.billingcycle, cur.code AS currency, h.amount AS renews_at, h.nextduedate, GREATEST(h.qty, 1) AS units,
         CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'),
         ro.monthly, ro.quarterly, ro.semiannually, ro.annually, ro.biennially, ro.triennially) AS DECIMAL(16,2)) AS old_price,
         CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'),
         rn.monthly, rn.quarterly, rn.semiannually, rn.annually, rn.biennially, rn.triennially) AS DECIMAL(16,2)) AS new_price
  FROM (
    SELECT MAX(id) AS id FROM tblupgrades WHERE type = 'package' AND status = 'Completed' GROUP BY relid
  ) last
  JOIN tblupgrades u ON u.id = last.id
  JOIN tblhosting h ON h.id = u.relid AND h.packageid = CAST(SUBSTRING_INDEX(u.newvalue, ',', 1) AS UNSIGNED)
  JOIN tblclients c ON c.id = h.userid
  JOIN tblcurrencies cur ON cur.id = c.currency
  JOIN tblproducts po ON po.id = CAST(u.originalvalue AS UNSIGNED)
  JOIN tblproducts pn ON pn.id = h.packageid
  JOIN tblpricing ro ON ro.type = 'product' AND ro.relid = po.id AND ro.currency = c.currency
  JOIN tblpricing rn ON rn.type = 'product' AND rn.relid = pn.id AND rn.currency = c.currency
  WHERE h.domainstatus IN ('Active', 'Suspended')
) z
WHERE z.renews_at = z.old_price * z.units AND z.old_price <> z.new_price AND z.new_price >= 0
ORDER BY z.nextduedate, z.service_id;
