-- Add-ons whose next due date is more than one billing cycle after the last period the client paid.
-- skipped_invoices = status of the invoices for those periods. Empty = none exists (never created, or deleted).
-- Read only. Run on a copy of the database.
SELECT x.item_id AS addon_id, x.hostingid AS service_id, x.userid AS client_id, x.name AS addon, x.months AS cycle_months, x.paid_period AS last_paid_period, x.nextduedate,
       FLOOR(TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) / x.months) - 1 AS periods_skipped,
       (FLOOR(TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) / x.months) - 1) * x.amount AS amount_not_billed,
       (SELECT GROUP_CONCAT(DISTINCT i.status ORDER BY i.status SEPARATOR ', ')
        FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid
        WHERE it.type = 'Addon' AND it.relid = x.item_id AND it.duedate > x.paid_period AND it.duedate < x.nextduedate) AS skipped_invoices
FROM (
  SELECT a.id AS item_id, a.hostingid, a.userid, COALESCE(NULLIF(a.name, ''), d.name) AS name, a.recurring AS amount, a.nextduedate, l.paid_period,
         CASE a.billingcycle WHEN 'Monthly' THEN 1 WHEN 'Quarterly' THEN 3 WHEN 'Semi-Annually' THEN 6 WHEN 'Annually' THEN 12 WHEN 'Biennially' THEN 24 WHEN 'Triennially' THEN 36 END AS months
  FROM tblhostingaddons a
  JOIN (
    SELECT it.relid, MAX(it.duedate) AS paid_period
    FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid AND i.status = 'Paid'
    WHERE it.type = 'Addon' AND it.duedate > '1000-01-01'
    GROUP BY it.relid
  ) l ON l.relid = a.id
  LEFT JOIN tbladdons d ON d.id = a.addonid
  WHERE a.status IN ('Active', 'Suspended') AND a.recurring > 0
    AND NOT EXISTS (SELECT 1 FROM tblupgrades u WHERE u.type = 'addon' AND u.relid = a.id AND u.date >= l.paid_period)
) x
WHERE FLOOR(TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) / x.months) > 1
ORDER BY amount_not_billed DESC, x.item_id;
