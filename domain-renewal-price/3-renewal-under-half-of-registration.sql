-- Renewal under half of the registration. Usually the two columns were swapped, or an old registrar price was left in the renewal column.
SELECT t.extension, c.code AS currency, r.msetupfee AS register_1y, n.msetupfee AS renew_1y
FROM tbldomainpricing t
JOIN tblpricing r ON r.type = 'domainregister' AND r.relid = t.id AND r.tsetupfee = 0
JOIN tblcurrencies c ON c.id = r.currency
JOIN tblpricing n ON n.type = 'domainrenew' AND n.relid = t.id AND n.currency = r.currency AND n.tsetupfee = 0
WHERE r.msetupfee > 0 AND n.msetupfee > 0 AND n.msetupfee < r.msetupfee * 0.5
ORDER BY t.extension, c.code;
