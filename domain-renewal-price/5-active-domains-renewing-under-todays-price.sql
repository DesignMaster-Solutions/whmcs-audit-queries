-- Active domains renewing under today's price. Compares what each active domain will be invoiced at renewal with today's renewal price for the same term, in the client's currency. Domains set to Do Not Renew and free domains are left out.
SELECT d.id, d.userid, d.domain, d.registrationperiod AS years,
       d.recurringamount AS renews_at, ELT(d.registrationperiod, p.msetupfee, p.qsetupfee, p.ssetupfee, p.asetupfee, p.bsetupfee) AS price_today
FROM tbldomains d
JOIN tblclients c ON c.id = d.userid
JOIN tbldomainpricing t ON t.extension = SUBSTRING(d.domain, LOCATE('.', d.domain))
JOIN tblpricing p ON p.type = 'domainrenew' AND p.relid = t.id AND p.currency = c.currency
  AND p.tsetupfee = 0
WHERE d.status = 'Active' AND d.donotrenew = 0 AND d.recurringamount > 0
  AND d.registrationperiod BETWEEN 1 AND 5
  AND d.recurringamount < ELT(d.registrationperiod, p.msetupfee, p.qsetupfee, p.ssetupfee, p.asetupfee, p.bsetupfee) - 0.01
ORDER BY d.recurringamount - ELT(d.registrationperiod, p.msetupfee, p.qsetupfee, p.ssetupfee, p.asetupfee, p.bsetupfee), d.id;
