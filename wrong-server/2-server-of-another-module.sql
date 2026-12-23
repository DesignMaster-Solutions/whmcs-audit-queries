-- Live services on a server of a different module than the product's: a cPanel plan pointing at a Plesk server, for example.
-- Common after a migration where only the product, or only the server, was changed.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, p.name AS product, p.servertype AS product_module, s.name AS server, s.type AS server_module, h.domainstatus AS status, h.domain
FROM tblhosting h
JOIN tblproducts p ON p.id = h.packageid
JOIN tblservers s ON s.id = h.server
WHERE h.domainstatus IN ('Active', 'Suspended') AND p.servertype <> '' AND s.type <> p.servertype
ORDER BY s.name, h.id;
