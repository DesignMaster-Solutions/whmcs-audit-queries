-- Same gateway transaction ID booked more than once (webhook or callback ran twice).
-- Read only. Run on a copy of the database.
SELECT gateway, transid, COUNT(*) AS times, GROUP_CONCAT(invoiceid ORDER BY id) AS invoice_ids
FROM tblaccounts
WHERE amountin > 0 AND transid <> '' AND gateway <> ''
GROUP BY gateway, transid
HAVING COUNT(*) > 1;
