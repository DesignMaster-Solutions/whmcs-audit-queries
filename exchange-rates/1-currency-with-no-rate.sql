-- Second currencies whose rate is still 1.00000, zero or negative.
-- WHMCS converts nothing with a rate of 1: 100.00 in one currency is 100.00 in the other.
-- Read only. Run on a copy of the database.
SELECT cur.id, cur.code, cur.rate, base.code AS default_currency,
  (SELECT COUNT(*) FROM tblclients c WHERE c.currency = cur.id) AS clients
FROM tblcurrencies cur
JOIN tblcurrencies base ON base.`default` = 1
WHERE cur.`default` = 0 AND (cur.rate <= 0 OR cur.rate = 1)
ORDER BY cur.code;
