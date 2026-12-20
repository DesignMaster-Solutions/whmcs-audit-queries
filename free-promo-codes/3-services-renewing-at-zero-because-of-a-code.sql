-- Live services ordered with a code that now renew at 0.00: the code has already cost you renewals.
-- Expiring the code does not change them; WHMCS stores the recurring amount on each service.
-- Free and one-time services are left out: they never renew.
-- Read only. Run on a copy of the database.
SELECT p.code, p.type, p.value, COUNT(*) AS live_services, SUM(h.amount = 0) AS renewing_at_zero
FROM tblhosting h
JOIN tblpromotions p ON p.id = h.promoid
WHERE h.domainstatus IN ('Active', 'Suspended')
  AND h.billingcycle NOT IN ('Free Account', 'One Time')
GROUP BY p.id, p.code, p.type, p.value
HAVING renewing_at_zero > 0
ORDER BY p.code;
