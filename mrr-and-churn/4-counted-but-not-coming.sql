-- Active items that query 1 counts and that will probably not pay: the client asked to cancel, or an invoice for it is 30 days late.
-- Take this money off before you plan with the total.
-- Read only. Run on a copy of the database.
SELECT r.type, r.id, r.userid, r.item, cur.code AS currency, ROUND(r.mrr, 2) AS mrr,
       DATE(q.asked) AS asked_to_cancel, u.oldest_due AS unpaid_since
FROM (
  SELECT 'Hosting' AS type, h.id, h.userid, h.domain AS item, h.amount / CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), 1, 3, 6, 12, 24, 36) AS UNSIGNED) AS mrr
  FROM tblhosting h
  WHERE h.domainstatus = 'Active'
  UNION ALL
  SELECT 'Addon', a.id, h.userid, h.domain, a.recurring / CAST(ELT(FIELD(a.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), 1, 3, 6, 12, 24, 36) AS UNSIGNED)
  FROM tblhostingaddons a
  JOIN tblhosting h ON h.id = a.hostingid
  WHERE a.status = 'Active'
  UNION ALL
  SELECT 'Domain', d.id, d.userid, d.domain, d.recurringamount / (12 * GREATEST(d.registrationperiod, 1))
  FROM tbldomains d
  WHERE d.status = 'Active' AND d.donotrenew = 0
) r
JOIN tblclients c ON c.id = r.userid
JOIN tblcurrencies cur ON cur.id = c.currency
LEFT JOIN (SELECT relid, MAX(date) AS asked FROM tblcancelrequests GROUP BY relid) q ON r.type = 'Hosting' AND q.relid = r.id
LEFT JOIN (
  SELECT ii.type, ii.relid, MIN(i.duedate) AS oldest_due
  FROM tblinvoiceitems ii
  JOIN tblinvoices i ON i.id = ii.invoiceid
  WHERE i.status IN ('Unpaid', 'Payment Pending', 'Overdue') AND i.duedate > '1000-01-01' AND i.duedate <= CURDATE() - INTERVAL 30 DAY
  GROUP BY ii.type, ii.relid
) u ON u.type = r.type AND u.relid = r.id
WHERE r.mrr > 0 AND (q.asked IS NOT NULL OR u.oldest_due IS NOT NULL)
ORDER BY r.mrr DESC, r.type, r.id;
