-- Two or more live services with the same username on the same server: they point at one account.
-- Suspend or terminate either one and the account the other client is paying for may go with it.
-- Read only. Run on a copy of the database.
SELECT s.name AS server, h.username, COUNT(*) AS live_services, COUNT(DISTINCT h.userid) AS clients,
       GROUP_CONCAT(h.id ORDER BY h.id SEPARATOR ', ') AS service_ids, MIN(h.domain) AS one_domain, MAX(h.domain) AS other_domain
FROM tblhosting h
JOIN tblservers s ON s.id = h.server
JOIN tblproducts p ON p.id = h.packageid
WHERE h.domainstatus IN ('Active', 'Suspended') AND h.username <> '' AND p.servertype <> ''
GROUP BY s.id, s.name, h.username
HAVING COUNT(*) > 1
ORDER BY clients DESC, s.id, h.username;
