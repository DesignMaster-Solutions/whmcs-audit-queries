-- Tax Support must read "on"; off voids every rule and every Apply Tax box. "Tax rules 0" with it on taxes nobody.
SELECT setting, value
FROM tblconfiguration
WHERE setting IN ('TaxEnabled', 'TaxDomains', 'TaxType')
UNION ALL
SELECT 'Tax rules', COUNT(*) FROM tbltax
ORDER BY setting;
