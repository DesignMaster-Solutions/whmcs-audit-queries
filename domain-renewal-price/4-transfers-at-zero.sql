-- Transfers at 0.00. A transfer in carries a paid year at the registrar, so at 0.00 you pay that year for the client. .br and .uk are left out because those registries transfer for free.
SELECT t.extension, c.code AS currency, x.msetupfee AS transfer_1y
FROM tbldomainpricing t
JOIN tblpricing r ON r.type = 'domainregister' AND r.relid = t.id AND r.tsetupfee = 0
JOIN tblcurrencies c ON c.id = r.currency
JOIN tblpricing x ON x.type = 'domaintransfer' AND x.relid = t.id AND x.currency = r.currency
  AND x.tsetupfee = 0
WHERE r.msetupfee >= 0 AND x.msetupfee = 0
  AND t.extension NOT LIKE '%.br' AND t.extension NOT LIKE '%.uk'
ORDER BY t.extension, c.code;
