-- Domain extensions with no register or no renew price in one of your currencies.
-- Without a renew price the domain cannot be renewed in that currency, and the renewal invoice is never created.
-- Read only. Run on a copy of the database.
SELECT t.extension, cur.code AS currency,
       IF(reg.id IS NULL, 'no price', 'priced') AS register,
       IF(ren.id IS NULL, 'no price', 'priced') AS renew
FROM tbldomainpricing t
CROSS JOIN tblcurrencies cur
LEFT JOIN tblpricing reg ON reg.type = 'domainregister' AND reg.relid = t.id AND reg.currency = cur.id
LEFT JOIN tblpricing ren ON ren.type = 'domainrenew' AND ren.relid = t.id AND ren.currency = cur.id
WHERE reg.id IS NULL OR ren.id IS NULL
ORDER BY cur.code, t.extension;
