-- Two product groups in the store with no payment method in common: a cart with both has no way to pay.
-- other_group empty = that group has no payment method even on its own.
-- Read only. Run on a copy of the database.
SELECT x.product_group, x.other_group, x.disabled_in_group, x.disabled_in_other
FROM (
  SELECT g.name AS product_group, IF(o.id = g.id, '', o.name) AS other_group, g.disabledgateways AS disabled_in_group,
    IF(o.id = g.id, '', o.disabledgateways) AS disabled_in_other, g.id AS group_id, o.id AS other_id,
    SUM(v.gateway IS NOT NULL AND NOT FIND_IN_SET(v.gateway, COALESCE(g.disabledgateways, ''))) AS left_in_group,
    SUM(v.gateway IS NOT NULL AND NOT FIND_IN_SET(v.gateway, COALESCE(o.disabledgateways, ''))) AS left_in_other,
    SUM(v.gateway IS NOT NULL AND NOT FIND_IN_SET(v.gateway, COALESCE(g.disabledgateways, '')) AND NOT FIND_IN_SET(v.gateway, COALESCE(o.disabledgateways, ''))) AS shared
  FROM tblproductgroups g
  JOIN tblproductgroups o ON o.id >= g.id AND o.hidden = 0
  LEFT JOIN tblpaymentgateways v ON v.setting = 'visible' AND v.value = 'on'
  WHERE g.hidden = 0
    AND EXISTS (SELECT 1 FROM tblproducts p WHERE p.gid = g.id AND p.hidden = 0 AND p.retired = 0)
    AND EXISTS (SELECT 1 FROM tblproducts p WHERE p.gid = o.id AND p.hidden = 0 AND p.retired = 0)
  GROUP BY g.id, o.id, g.name, o.name, g.disabledgateways, o.disabledgateways
) x
WHERE x.shared = 0 AND (x.group_id = x.other_id OR (x.left_in_group > 0 AND x.left_in_other > 0))
ORDER BY x.product_group, x.group_id, x.other_group, x.other_id;
