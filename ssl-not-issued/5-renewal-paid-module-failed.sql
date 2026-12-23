-- Active services and add-ons (SSL, backup, e-mail...) whose renewal the client paid and the module refused, with no successful renewal since.
-- WHMCS writes "Module Renew Failed" to the Activity Log and goes on billing. paid_since = what the client has paid from the first failure on.
-- Read only. Run on a copy of the database.
SELECT x.client_id, x.service_id, x.addon_id, x.product, x.domain, x.failures, DATE(x.first_failed) AS first_failed, DATE(e.date) AS last_failed,
       SUM(ii.amount) AS paid_since, SUBSTRING_INDEX(e.description, ' - Error: ', -1) AS last_error
FROM (
  SELECT h.userid AS client_id, h.id AS service_id, NULL AS addon_id, p.name AS product, h.domain, COUNT(*) AS failures, MIN(l.date) AS first_failed, MAX(l.id) AS last_id
  FROM tblactivitylog l
  JOIN tblhosting h ON h.id = CAST(SUBSTRING(l.description, 35) AS UNSIGNED)
  LEFT JOIN tblproducts p ON p.id = h.packageid
  LEFT JOIN (SELECT CAST(SUBSTRING(description, 39) AS UNSIGNED) AS item_id, MAX(id) AS last_ok FROM tblactivitylog
             WHERE description LIKE 'Module Renew Successful - Service ID: %' GROUP BY 1) ok ON ok.item_id = h.id
  WHERE l.description LIKE 'Module Renew Failed - Service ID: %' AND h.domainstatus = 'Active' AND l.id > COALESCE(ok.last_ok, 0)
  GROUP BY h.userid, h.id, p.name, h.domain
  UNION ALL
  SELECT h.userid, h.id, ha.id, COALESCE(NULLIF(ha.name, ''), a.name), h.domain, COUNT(*), MIN(l.date), MAX(l.id)
  FROM tblactivitylog l
  JOIN tblhostingaddons ha ON ha.id = CAST(SUBSTRING(l.description, 33) AS UNSIGNED)
  JOIN tblhosting h ON h.id = ha.hostingid
  LEFT JOIN tbladdons a ON a.id = ha.addonid
  LEFT JOIN (SELECT CAST(SUBSTRING(description, 37) AS UNSIGNED) AS item_id, MAX(id) AS last_ok FROM tblactivitylog
             WHERE description LIKE 'Module Renew Successful - Addon ID: %' GROUP BY 1) ok ON ok.item_id = ha.id
  WHERE l.description LIKE 'Module Renew Failed - Addon ID: %' AND ha.status = 'Active' AND l.id > COALESCE(ok.last_ok, 0)
  GROUP BY h.userid, h.id, ha.id, ha.name, a.name, h.domain
) x
JOIN tblactivitylog e ON e.id = x.last_id
JOIN tblinvoiceitems ii ON (x.addon_id IS NULL AND ii.type = 'Hosting' AND ii.relid = x.service_id) OR (ii.type = 'Addon' AND ii.relid = x.addon_id)
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status = 'Paid' AND ii.amount > 0 AND DATE(i.datepaid) >= DATE(x.first_failed)
GROUP BY x.client_id, x.service_id, x.addon_id, x.product, x.domain, x.failures, x.first_failed, e.date, e.description
ORDER BY x.first_failed, x.service_id, x.addon_id;
