-- Enabled servers with as many live services as their Maximum No. of Accounts, or more.
-- other_servers counts the other enabled servers of the same module. With 0, WHMCS keeps creating accounts on the full one.
-- Read only. Run on a copy of the database.
SELECT s.id AS server_id, s.name AS server, s.type AS module, COUNT(*) AS live_services, s.maxaccounts AS maximum,
       (SELECT COUNT(*) FROM tblservers o WHERE o.type = s.type AND o.disabled = 0 AND o.id <> s.id) AS other_servers
FROM tblservers s
JOIN tblhosting h ON h.server = s.id
WHERE s.disabled = 0 AND s.maxaccounts > 0 AND h.domainstatus IN ('Active', 'Suspended')
GROUP BY s.id, s.name, s.type, s.maxaccounts
HAVING COUNT(*) >= s.maxaccounts
ORDER BY COUNT(*) - s.maxaccounts DESC, s.id;
