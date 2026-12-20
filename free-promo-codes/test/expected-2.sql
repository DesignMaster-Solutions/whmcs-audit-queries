SELECT 6 AS id, 'HALFLIFE' AS code, '50.00' AS value, 7 AS uses, '0000-00-00' AS expirationdate
UNION ALL SELECT 11, 'SPRING', '70.00', 0, CAST(CURDATE() AS CHAR);
