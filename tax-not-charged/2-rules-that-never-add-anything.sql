-- 0% or above 100% (1700 typed for 17), no name, or a country saved as a word: WHMCS matches the 2-letter code only.
SELECT id, level, name, country, state, taxrate
FROM tbltax
WHERE taxrate <= 0 OR taxrate > 100 OR TRIM(name) = ''
  OR (TRIM(country) <> '' AND LOWER(TRIM(country)) <> 'any'
      AND TRIM(country) NOT REGEXP '^[A-Za-z]{2}$')
ORDER BY id;
