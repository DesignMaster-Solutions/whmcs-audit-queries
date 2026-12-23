-- Servers disabled in WHMCS that still have live services on them, with how many and the first renewal date.
-- Read only. Run on a copy of the database.
SELECT s.id AS server_id, s.name AS server, s.type AS module, COUNT(*) AS live_services, MIN(CASE WHEN h.nextduedate > '1000-01-01' THEN h.nextduedate END) AS first_renewal
FROM tblservers s
JOIN tblhosting h ON h.server = s.id
WHERE s.disabled = 1 AND h.domainstatus IN ('Active', 'Suspended')
GROUP BY s.id, s.name, s.type
ORDER BY live_services DESC, s.id;
