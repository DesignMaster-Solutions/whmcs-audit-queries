-- Paid services and add-ons that are closed and have no termination date: nobody can say in which month they were lost.
-- It happens when someone changes the status by hand instead of using the Terminate command. last_paid helps to find the real month.
-- Orders cancelled before the first payment are left out: their next due date never moved past the registration date.
-- Read only. Run on a copy of the database.
SELECT 'Hosting' AS type, h.id, h.userid, h.domain AS item, h.domainstatus AS status, h.regdate, h.nextduedate,
       (SELECT DATE(MAX(i.datepaid)) FROM tblinvoiceitems ii JOIN tblinvoices i ON i.id = ii.invoiceid
        WHERE ii.type = 'Hosting' AND ii.relid = h.id AND i.status = 'Paid') AS last_paid,
       ROUND(h.amount / CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), 1, 3, 6, 12, 24, 36) AS UNSIGNED), 2) AS mrr
FROM tblhosting h
WHERE h.domainstatus IN ('Terminated', 'Cancelled') AND COALESCE(h.termination_date, '0000-00-00') < '1000-01-01'
  AND (h.nextduedate > h.regdate OR h.nextduedate < '1000-01-01') AND h.amount > 0 AND h.billingcycle IN ('Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially')
UNION ALL
SELECT 'Addon', a.id, h.userid, h.domain, a.status, a.regdate, a.nextduedate,
       (SELECT DATE(MAX(i.datepaid)) FROM tblinvoiceitems ii JOIN tblinvoices i ON i.id = ii.invoiceid
        WHERE ii.type = 'Addon' AND ii.relid = a.id AND i.status = 'Paid') AS last_paid,
       ROUND(a.recurring / CAST(ELT(FIELD(a.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), 1, 3, 6, 12, 24, 36) AS UNSIGNED), 2) AS mrr
FROM tblhostingaddons a
JOIN tblhosting h ON h.id = a.hostingid
WHERE a.status IN ('Terminated', 'Cancelled') AND COALESCE(a.termination_date, '0000-00-00') < '1000-01-01'
  AND (a.nextduedate > a.regdate OR a.nextduedate < '1000-01-01') AND a.recurring > 0 AND a.billingcycle IN ('Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially')
ORDER BY nextduedate DESC, type, id;
