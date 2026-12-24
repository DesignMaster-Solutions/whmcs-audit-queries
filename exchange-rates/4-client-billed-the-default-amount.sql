-- Open services and domains of clients in a second currency that renew at the number you charge in the default one.
-- Changing a client's currency does not convert the recurring amounts: 100.00 stays 100.00 in the new currency.
-- own_price is the price in the client's currency today; empty = none.
-- Read only. Run on a copy of the database.
SELECT 'service' AS item_type, h.id AS item_id, h.userid, h.domain, h.billingcycle, h.amount, cur.code AS client_currency,
  base.code AS default_currency, IF(x.own_price > 0, x.own_price, NULL) AS own_price
FROM tblhosting h
JOIN tblclients c ON c.id = h.userid
JOIN tblcurrencies cur ON cur.id = c.currency AND cur.`default` = 0
JOIN tblcurrencies base ON base.`default` = 1
JOIN (
  SELECT s.id,
    CASE s.billingcycle WHEN 'Monthly' THEN d.monthly WHEN 'Quarterly' THEN d.quarterly WHEN 'Semi-Annually' THEN d.semiannually
      WHEN 'Annually' THEN d.annually WHEN 'Biennially' THEN d.biennially WHEN 'Triennially' THEN d.triennially END AS default_price,
    CASE s.billingcycle WHEN 'Monthly' THEN r.monthly WHEN 'Quarterly' THEN r.quarterly WHEN 'Semi-Annually' THEN r.semiannually
      WHEN 'Annually' THEN r.annually WHEN 'Biennially' THEN r.biennially WHEN 'Triennially' THEN r.triennially END AS own_price
  FROM tblhosting s
  JOIN tblclients sc ON sc.id = s.userid
  JOIN tblcurrencies sb ON sb.`default` = 1
  JOIN tblpricing d ON d.type = 'product' AND d.relid = s.packageid AND d.currency = sb.id
  LEFT JOIN tblpricing r ON r.type = 'product' AND r.relid = s.packageid AND r.currency = sc.currency
) x ON x.id = h.id
WHERE h.domainstatus IN ('Active', 'Suspended') AND h.amount > 0 AND h.amount = x.default_price
  AND (x.own_price IS NULL OR x.own_price <> h.amount)
UNION ALL
SELECT 'domain', dom.id, dom.userid, dom.domain, '1 year', dom.recurringamount, cur.code, base.code, IF(r.msetupfee > 0, r.msetupfee, NULL)
FROM tbldomains dom
JOIN tblclients c ON c.id = dom.userid
JOIN tblcurrencies cur ON cur.id = c.currency AND cur.`default` = 0
JOIN tblcurrencies base ON base.`default` = 1
JOIN tbldomainpricing t ON t.extension = SUBSTRING(dom.domain, LOCATE('.', dom.domain))
JOIN tblpricing d ON d.type = 'domainrenew' AND d.relid = t.id AND d.currency = base.id AND d.tsetupfee = 0
LEFT JOIN tblpricing r ON r.type = 'domainrenew' AND r.relid = t.id AND r.currency = cur.id AND r.tsetupfee = 0
WHERE dom.status = 'Active' AND dom.registrationperiod = 1 AND dom.recurringamount > 0 AND dom.recurringamount = d.msetupfee
  AND (r.msetupfee IS NULL OR r.msetupfee <> dom.recurringamount)
ORDER BY item_type, item_id;
