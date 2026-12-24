-- Payment gateways set to "Convert To For Processing" a currency that was deleted or has no rate.
-- Read only. Run on a copy of the database.
SELECT g.gateway, g.value AS convert_to_id, cur.code, cur.rate
FROM tblpaymentgateways g
LEFT JOIN tblcurrencies cur ON cur.id = g.value
WHERE g.setting = 'convertto' AND g.value NOT IN ('', '0')
  AND (cur.id IS NULL OR (cur.`default` = 0 AND (cur.rate <= 0 OR cur.rate = 1)))
ORDER BY g.gateway;
