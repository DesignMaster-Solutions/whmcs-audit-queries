-- A second order still Pending, with an open invoice, for something the same client already has live.
-- The client gets reminders for it, and paying it buys the same thing again. Read only. Run on a copy of the database.
SELECT c.item, c.client_id, c.name, c.pending_id, c.live_id, i.id AS invoice_id, i.duedate, i.total AS invoice_total
FROM (
  SELECT 'service' AS item, h.userid AS client_id, LOWER(TRIM(h.domain)) AS name, h.id AS pending_id, MIN(g.id) AS live_id
  FROM tblhosting h
  JOIN tblhosting g ON g.userid = h.userid AND g.packageid = h.packageid
   AND TRIM(LEADING 'www.' FROM LOWER(TRIM(g.domain))) = TRIM(LEADING 'www.' FROM LOWER(TRIM(h.domain)))
  WHERE h.domainstatus = 'Pending' AND g.domainstatus IN ('Active', 'Suspended') AND h.domain <> ''
  GROUP BY h.userid, h.domain, h.id
  UNION ALL
  SELECT 'domain', d.userid, LOWER(TRIM(d.domain)), d.id, MIN(e.id)
  FROM tbldomains d
  JOIN tbldomains e ON e.userid = d.userid AND LOWER(TRIM(e.domain)) = LOWER(TRIM(d.domain))
  WHERE d.status IN ('Pending', 'Pending Registration', 'Pending Transfer') AND e.status IN ('Active', 'Grace', 'Redemption')
  GROUP BY d.userid, d.domain, d.id
) AS c
JOIN (
  SELECT DISTINCT invoiceid, relid, CASE WHEN type = 'Hosting' THEN 'service' ELSE 'domain' END AS item
  FROM tblinvoiceitems
  WHERE type IN ('Hosting', 'DomainRegister', 'DomainTransfer')
) AS x ON x.relid = c.pending_id AND x.item = c.item
JOIN tblinvoices i ON i.id = x.invoiceid
WHERE i.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections')
ORDER BY i.duedate, i.id, c.pending_id;
