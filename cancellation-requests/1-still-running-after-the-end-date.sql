-- The client asked to cancel, the date to end the service passed, and it is still Active or Suspended.
-- WHMCS does not invoice a service with a pending request, so it keeps running for free.
-- Requests that came due since yesterday are left out, so a cron that has not run yet does not show up.
-- Read only. Run on a copy of the database.
SELECT h.id, h.userid, h.domain, h.domainstatus, r.type, DATE(r.date) AS requested,
       CASE WHEN r.type = 'Immediate' THEN DATE(r.date) ELSE GREATEST(DATE(r.date), h.nextduedate) END AS should_have_ended,
       h.billingcycle, h.amount
FROM tblcancelrequests r
JOIN (SELECT MAX(id) AS id FROM tblcancelrequests GROUP BY relid) latest ON latest.id = r.id
JOIN tblhosting h ON h.id = r.relid
WHERE h.domainstatus IN ('Active', 'Suspended')
  AND r.date < CURDATE() - INTERVAL 1 DAY
  AND (r.type = 'Immediate' OR (h.nextduedate > '1000-01-01' AND h.nextduedate < CURDATE() - INTERVAL 1 DAY))
ORDER BY should_have_ended, h.id;
