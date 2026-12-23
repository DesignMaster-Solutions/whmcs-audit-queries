-- Clients whose profile still names a payment gateway that is not active any more. No default at all is normal and is not listed.
-- open_items counts their active and suspended services, add-ons and domains.
-- Read only. Run on a copy of the database.
SELECT c.id AS client_id, c.status, c.defaultgateway AS gateway,
       (SELECT COUNT(*) FROM tblhosting h WHERE h.userid = c.id AND h.domainstatus IN ('Active', 'Suspended'))
     + (SELECT COUNT(*) FROM tblhostingaddons a WHERE a.userid = c.id AND a.status IN ('Active', 'Suspended'))
     + (SELECT COUNT(*) FROM tbldomains d WHERE d.userid = c.id AND d.status = 'Active') AS open_items
FROM tblclients c
WHERE c.defaultgateway <> '' AND c.status <> 'Closed'
  AND NOT EXISTS (SELECT 1 FROM tblpaymentgateways g WHERE g.gateway = c.defaultgateway AND g.setting = 'name')
ORDER BY open_items DESC, c.id;
