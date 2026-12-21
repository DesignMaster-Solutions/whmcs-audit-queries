-- Registration or renewal at 0.00. A blank field saved as 0.00 instead of -1. Unless it is a real offer, every order or renewal is paid to the registrar out of your pocket.
SELECT t.extension, c.code AS currency, r.msetupfee AS register_1y, n.msetupfee AS renew_1y
FROM tbldomainpricing t
JOIN tblpricing r ON r.type = 'domainregister' AND r.relid = t.id AND r.tsetupfee = 0
JOIN tblcurrencies c ON c.id = r.currency
JOIN tblpricing n ON n.type = 'domainrenew' AND n.relid = t.id AND n.currency = r.currency AND n.tsetupfee = 0
WHERE r.msetupfee >= 0 AND n.msetupfee >= 0
  AND (r.msetupfee = 0 OR n.msetupfee = 0)
ORDER BY t.extension, c.code;
