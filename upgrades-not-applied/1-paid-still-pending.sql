-- Upgrades and downgrades the client paid for (or that cost nothing) that WHMCS never marked as completed.
-- already_there = yes: the service is on the new product and cycle anyway, so only the upgrade record is stuck. Empty for option and add-on upgrades.
-- Read only. Run on a copy of the database.
SELECT u.id AS upgrade_id, u.type, x.kind, x.item_id, x.userid AS client_id, x.name, x.status, u.date AS ordered_on, u.amount,
       u.orderid AS order_id, o.invoiceid AS invoice_id, CASE WHEN COALESCE(o.invoiceid, 0) = 0 THEN 'no invoice' ELSE COALESCE(i.status, 'deleted') END AS invoice_status,
       CASE WHEN u.type <> 'package' THEN NULL
            WHEN x.packageid = CAST(SUBSTRING_INDEX(u.newvalue, ',', 1) AS UNSIGNED)
             AND REPLACE(REPLACE(LOWER(x.billingcycle), '-', ''), ' ', '') LIKE CONCAT(SUBSTRING_INDEX(u.newvalue, ',', -1), '%') THEN 'yes'
            ELSE 'no' END AS already_there
FROM tblupgrades u
JOIN (
  SELECT 'service' AS kind, h.id AS item_id, h.userid, h.domain AS name, h.domainstatus AS status, h.packageid, h.billingcycle FROM tblhosting h
  UNION ALL
  SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), d.name), a.status, NULL, NULL
  FROM tblhostingaddons a LEFT JOIN tbladdons d ON d.id = a.addonid
) x ON x.kind = CASE WHEN u.type = 'addon' THEN 'addon' ELSE 'service' END AND x.item_id = u.relid
LEFT JOIN tblorders o ON o.id = u.orderid
LEFT JOIN tblinvoices i ON i.id = o.invoiceid
WHERE u.status = 'Pending' AND (u.paid = 'Y' OR i.status = 'Paid')
  AND x.status IN ('Active', 'Suspended')
ORDER BY u.date, u.id;
