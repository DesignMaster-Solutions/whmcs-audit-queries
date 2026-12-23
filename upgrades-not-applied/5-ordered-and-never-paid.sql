-- Upgrades and downgrades ordered 7 days ago or more, not paid and not applied. The client asked for a bigger plan and nobody followed up.
-- Read only. Run on a copy of the database.
SELECT u.id AS upgrade_id, u.type, x.kind, x.item_id, x.userid AS client_id, x.name, x.status, u.date AS ordered_on,
       DATEDIFF(CURDATE(), u.date) AS days_waiting, u.amount, u.orderid AS order_id, o.invoiceid AS invoice_id, CASE WHEN COALESCE(o.invoiceid, 0) = 0 THEN 'no invoice' ELSE COALESCE(i.status, 'deleted') END AS invoice_status
FROM tblupgrades u
JOIN (
  SELECT 'service' AS kind, h.id AS item_id, h.userid, h.domain AS name, h.domainstatus AS status FROM tblhosting h
  UNION ALL
  SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), d.name), a.status
  FROM tblhostingaddons a LEFT JOIN tbladdons d ON d.id = a.addonid
) x ON x.kind = CASE WHEN u.type = 'addon' THEN 'addon' ELSE 'service' END AND x.item_id = u.relid
LEFT JOIN tblorders o ON o.id = u.orderid
LEFT JOIN tblinvoices i ON i.id = o.invoiceid
WHERE u.status = 'Pending' AND u.paid = 'N' AND COALESCE(i.status, '') <> 'Paid'
  AND x.status IN ('Active', 'Suspended') AND DATEDIFF(CURDATE(), u.date) >= 7
ORDER BY u.date, u.id;
