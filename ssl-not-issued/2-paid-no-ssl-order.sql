-- Active SSL certificates the client has paid for with no SSL order behind them: nothing was ever sent to the provider.
-- An SSL product here = a product or add-on that did create an SSL order for some other client.
-- Read only. Run on a copy of the database.
SELECT x.client_id, x.service_id, x.addon_id, x.product, x.domain, DATE(MIN(i.datepaid)) AS first_paid, DATE(MAX(i.datepaid)) AS last_paid, SUM(ii.amount) AS total_paid
FROM (
  SELECT h.userid AS client_id, h.id AS service_id, NULL AS addon_id, p.name AS product, h.domain
  FROM tblhosting h
  JOIN tblproducts p ON p.id = h.packageid
  WHERE h.domainstatus = 'Active'
    AND h.packageid IN (SELECT o.packageid FROM tblsslorders s JOIN tblhosting o ON o.id = s.serviceid WHERE s.addon_id = 0)
    AND NOT EXISTS (SELECT 1 FROM tblsslorders s WHERE s.serviceid = h.id AND s.addon_id = 0)
  UNION ALL
  SELECT h.userid, h.id, ha.id, COALESCE(NULLIF(ha.name, ''), a.name), h.domain
  FROM tblhostingaddons ha
  JOIN tblhosting h ON h.id = ha.hostingid
  JOIN tbladdons a ON a.id = ha.addonid
  WHERE ha.status = 'Active'
    AND ha.addonid IN (SELECT o.addonid FROM tblsslorders s JOIN tblhostingaddons o ON o.id = s.addon_id)
    AND NOT EXISTS (SELECT 1 FROM tblsslorders s WHERE s.addon_id = ha.id)
) x
JOIN tblinvoiceitems ii ON (x.addon_id IS NULL AND ii.type = 'Hosting' AND ii.relid = x.service_id) OR (ii.type = 'Addon' AND ii.relid = x.addon_id)
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status = 'Paid' AND ii.amount > 0
GROUP BY x.client_id, x.service_id, x.addon_id, x.product, x.domain
ORDER BY first_paid, x.service_id, x.addon_id;
