-- Upgrades marked Completed that had a price and were never paid: the client got the new plan and the difference was not collected.
-- Read only. Run on a copy of the database.
SELECT u.id AS upgrade_id, u.type, x.kind, x.item_id, x.userid AS client_id, x.name, x.status, u.date AS ordered_on, u.amount,
       u.orderid AS order_id, o.invoiceid AS invoice_id, CASE WHEN COALESCE(o.invoiceid, 0) = 0 THEN 'no invoice' ELSE COALESCE(i.status, 'deleted') END AS invoice_status
FROM tblupgrades u
JOIN (
  SELECT 'service' AS kind, h.id AS item_id, h.userid, h.domain AS name, h.domainstatus AS status FROM tblhosting h
  UNION ALL
  SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), d.name), a.status
  FROM tblhostingaddons a LEFT JOIN tbladdons d ON d.id = a.addonid
) x ON x.kind = CASE WHEN u.type = 'addon' THEN 'addon' ELSE 'service' END AND x.item_id = u.relid
LEFT JOIN tblorders o ON o.id = u.orderid
LEFT JOIN tblinvoices i ON i.id = o.invoiceid
WHERE u.status = 'Completed' AND u.paid = 'N' AND u.amount > 0 AND COALESCE(i.status, '') <> 'Paid'
  AND x.status IN ('Active', 'Suspended')
ORDER BY u.date DESC, u.id DESC;
