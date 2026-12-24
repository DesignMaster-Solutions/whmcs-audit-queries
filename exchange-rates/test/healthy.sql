-- The same install put right: every currency with a fresh rate, prices converted, amounts and transactions in the right currency.
UPDATE tblcurrencies SET rate = 0.80000 WHERE code = 'GBP';
UPDATE tblcurrencies SET rate = 150.00000 WHERE code = 'JPY';
INSERT INTO tblactivitylog (date, description)
 SELECT '2026-12-20 09:00:00', CONCAT('Updated ', code, ' Exchange Rate to ', rate) FROM tblcurrencies WHERE `default` = 0;
UPDATE tblpricing r JOIN tblcurrencies c ON c.id = r.currency AND c.`default` = 0
 JOIN tblpricing d ON d.type = r.type AND d.relid = r.relid AND d.currency = 1 AND (d.type NOT LIKE 'domain%' OR d.tsetupfee = r.tsetupfee)
 SET r.msetupfee = d.msetupfee * c.rate, r.monthly = d.monthly * c.rate, r.quarterly = d.quarterly * c.rate, r.semiannually = d.semiannually * c.rate,
  r.annually = d.annually * c.rate, r.biennially = d.biennially * c.rate, r.triennially = d.triennially * c.rate;
UPDATE tblhosting h JOIN tblclients c ON c.id = h.userid JOIN tblcurrencies cur ON cur.id = c.currency SET h.amount = h.amount * cur.rate;
UPDATE tbldomains d JOIN tblclients c ON c.id = d.userid JOIN tblcurrencies cur ON cur.id = c.currency SET d.recurringamount = d.recurringamount * cur.rate;
UPDATE tblaccounts a LEFT JOIN tblclients c ON c.id = a.userid JOIN tblcurrencies cur ON cur.id = COALESCE(c.currency, a.currency) SET a.rate = cur.rate;
DELETE FROM tblpaymentgateways WHERE gateway = 'deleted';
