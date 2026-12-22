-- Add-ons (SSL, backup, extra IP...) the client paid for at least a day ago that are still Pending.
-- An add-on is easy to miss: its service can be Active and look fine in the client list.
-- setup_rule reads like in query 1. Read only. Run on a copy of the database.
SELECT a.id, a.userid, COALESCE(NULLIF(a.name, ''), ad.name) AS addon, ad.autoactivate AS setup_rule,
       a.hostingid AS service_id, h.domainstatus AS service_status, MIN(i.id) AS invoice_id, MIN(i.datepaid) AS paid_on
FROM tblhostingaddons a
JOIN tblinvoiceitems ii ON ii.type = 'Addon' AND ii.relid = a.id
JOIN tblinvoices i ON i.id = ii.invoiceid
LEFT JOIN tbladdons ad ON ad.id = a.addonid
LEFT JOIN tblhosting h ON h.id = a.hostingid
WHERE a.status = 'Pending' AND i.status = 'Paid' AND ii.amount > 0
  AND i.datepaid < CURDATE() - INTERVAL 1 DAY
GROUP BY a.id, a.userid, a.name, ad.name, ad.autoactivate, a.hostingid, h.domainstatus
ORDER BY paid_on, a.id;
