-- Clients on a card gateway with automatic card charges turned off in their profile: the cron skips them, card saved or not.
-- saved_cards = methods this gateway could charge if you turned it back on. Read only. Run on a copy of the database.
SELECT x.userid, x.paymentmethod, COUNT(*) AS items, MIN(x.nextduedate) AS first_due, SUM(x.amount) AS renewal_total,
       (SELECT COUNT(*) FROM tblpaymethods p
        WHERE p.userid = x.userid AND p.deleted_at IS NULL
          AND COALESCE(p.gateway_name, '') IN ('', x.paymentmethod)) AS saved_cards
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
JOIN tblclients c ON c.id = x.userid AND c.disableautocc = 1
GROUP BY x.userid, x.paymentmethod
ORDER BY first_due, x.userid;
