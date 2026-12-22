-- Clients whose saved cards will all be expired when something renews in the next 60 days: the charge will be declined, or the card already deleted.
-- first_due = the first renewal no saved card reaches. last_card_expiry = the last day of their longest-lasting card.
-- A client with another usable method (a card that lasts longer, a bank account) is left out. Read only. Run on a copy of the database.
SELECT x.userid, x.paymentmethod, COUNT(*) AS items, MIN(x.nextduedate) AS first_due, SUM(x.amount) AS renewal_total,
       (SELECT DATE(MAX(e.expiry_date)) FROM tblpaymethods m JOIN tblcreditcards e ON e.pay_method_id = m.id
        WHERE m.userid = x.userid AND m.deleted_at IS NULL
          AND COALESCE(m.gateway_name, '') IN ('', x.paymentmethod)) AS last_card_expiry
FROM (
  SELECT userid, paymentmethod, nextduedate, amount FROM tblhosting
  WHERE domainstatus IN ('Active', 'Suspended') AND amount > 0 AND billingcycle NOT IN ('One Time', 'Free Account')
  UNION ALL
  SELECT userid, paymentmethod, nextduedate, recurring FROM tblhostingaddons
  WHERE status IN ('Active', 'Suspended') AND recurring > 0 AND billingcycle NOT IN ('One Time', 'Free', 'Free Account')
  UNION ALL
  SELECT userid, paymentmethod, nextduedate, recurringamount FROM tbldomains
  WHERE status = 'Active' AND recurringamount > 0 AND donotrenew = 0
) AS x
JOIN tblpaymentgateways g ON g.gateway = x.paymentmethod AND g.setting = 'type' AND g.value = 'CC'
JOIN tblclients c ON c.id = x.userid AND c.disableautocc = 0
WHERE x.nextduedate <= CURDATE() + INTERVAL 60 DAY
  AND EXISTS (
    SELECT 1 FROM tblpaymethods p
    WHERE p.userid = x.userid AND p.deleted_at IS NULL
      AND COALESCE(p.gateway_name, '') IN ('', x.paymentmethod))
  AND NOT EXISTS (
    SELECT 1 FROM tblpaymethods p LEFT JOIN tblcreditcards k ON k.pay_method_id = p.id
    WHERE p.userid = x.userid AND p.deleted_at IS NULL
      AND COALESCE(p.gateway_name, '') IN ('', x.paymentmethod)
      AND (k.expiry_date IS NULL OR k.expiry_date < '1971-01-01' OR k.expiry_date >= GREATEST(x.nextduedate, CURDATE())))
GROUP BY x.userid, x.paymentmethod
ORDER BY first_due, x.userid;
