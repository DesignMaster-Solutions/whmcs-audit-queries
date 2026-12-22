-- Clients with live services, add-ons or domains on a card gateway and no saved card that gateway can charge: WHMCS will not collect the renewal.
-- last_card_removed = when their last card was deleted (WHMCS deletes expired cards on the 1st of the month). NULL = no deleted card on record.
-- cards_on_other_gateways = saved cards that belong to another gateway, usually the old one after a switch: this gateway cannot charge them.
-- Clients with automatic card charges turned off are in query 3. Read only. Run on a copy of the database.
SELECT x.userid, x.paymentmethod, COUNT(*) AS items, MIN(x.nextduedate) AS first_due, SUM(x.amount) AS renewal_total,
       (SELECT MAX(r.deleted_at) FROM tblpaymethods r WHERE r.userid = x.userid) AS last_card_removed,
       (SELECT COUNT(*) FROM tblpaymethods o WHERE o.userid = x.userid AND o.deleted_at IS NULL) AS cards_on_other_gateways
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
WHERE NOT EXISTS (
  SELECT 1 FROM tblpaymethods p
  WHERE p.userid = x.userid AND p.deleted_at IS NULL
    AND COALESCE(p.gateway_name, '') IN ('', x.paymentmethod))
GROUP BY x.userid, x.paymentmethod
ORDER BY first_due, x.userid;
