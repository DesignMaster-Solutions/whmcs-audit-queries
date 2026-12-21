-- Same level, country and state: WHMCS applies the first rule it finds, so the other never fires.
SELECT level, UPPER(TRIM(country)) AS country, LOWER(TRIM(state)) AS state,
       COUNT(*) AS rules, GROUP_CONCAT(id ORDER BY id) AS ids
FROM tbltax
GROUP BY level, UPPER(TRIM(country)), LOWER(TRIM(state))
HAVING rules > 1
ORDER BY level, country, state;
