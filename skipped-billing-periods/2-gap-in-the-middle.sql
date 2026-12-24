-- Services billed again after a hole: a period from the last two years with no invoice, between two that have one.
-- Query 1 cannot see it, because the client has paid a later period since.
-- paid_custom_lines = paid lines typed by hand in the hole that name the domain. Above 0, the client may have paid that way.
-- Read only. Run on a copy of the database. Needs MySQL 8 or MariaDB 10.2 or newer.
SELECT x.service_id, x.client_id, x.domain, x.status, x.months AS cycle_months, x.billed_period AS last_period_before, x.next_period AS next_period_billed,
       FLOOR(TIMESTAMPDIFF(MONTH, x.billed_period, x.next_period + INTERVAL 7 DAY) / x.months) - 1 AS periods_missing,
       (FLOOR(TIMESTAMPDIFF(MONTH, x.billed_period, x.next_period + INTERVAL 7 DAY) / x.months) - 1) * x.amount AS amount_not_billed,
       (SELECT COUNT(*)
        FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid AND i.userid = x.client_id AND i.status = 'Paid'
        WHERE it.type = '' AND x.domain <> '' AND i.duedate > x.billed_period AND i.duedate < x.next_period AND LOCATE(x.domain, it.description) > 0) AS paid_custom_lines
FROM (
  SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.domainstatus AS status, b.*,
         CASE h.billingcycle WHEN 'Monthly' THEN 1 WHEN 'Quarterly' THEN 3 WHEN 'Semi-Annually' THEN 6 WHEN 'Annually' THEN 12 WHEN 'Biennially' THEN 24 WHEN 'Triennially' THEN 36 END AS months
  FROM tblhosting h
  JOIN (
    SELECT it.relid, it.duedate AS billed_period, MAX(it.amount) AS amount,
           LAG(it.duedate) OVER (PARTITION BY it.relid ORDER BY it.duedate) AS period_before,
           LAG(MAX(it.amount)) OVER (PARTITION BY it.relid ORDER BY it.duedate) AS amount_before,
           LEAD(it.duedate) OVER (PARTITION BY it.relid ORDER BY it.duedate) AS next_period
    FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid AND i.status NOT IN ('Cancelled', 'Draft')
    WHERE it.type = 'Hosting' AND it.duedate > '1000-01-01'
    GROUP BY it.relid, it.duedate
  ) b ON b.relid = h.id
  WHERE h.domainstatus IN ('Active', 'Suspended')
) x
WHERE FLOOR(TIMESTAMPDIFF(MONTH, x.billed_period, x.next_period + INTERVAL 7 DAY) / x.months) > 1
  AND x.next_period >= CURDATE() - INTERVAL 2 YEAR AND x.amount > 0
  -- the invoice before the hole covered one cycle of today's length: same distance and about the same price as the one before it
  AND x.period_before >= x.billed_period - INTERVAL x.months MONTH - INTERVAL 7 DAY AND x.amount < x.amount_before * 1.5
ORDER BY x.next_period DESC, x.service_id;
