-- Services whose next due date is more than one billing cycle after the last period the client paid: the months in between were never billed.
-- skipped_invoices = status of the invoices for those periods. Empty = none exists (never created, or deleted).
-- paid_custom_lines = paid lines typed by hand since then that name the domain. Above 0, the client may have paid that way: open those invoices.
-- Read only. Run on a copy of the database.
SELECT x.item_id AS service_id, x.userid AS client_id, x.domain, x.months AS cycle_months, x.paid_period AS last_paid_period, x.nextduedate,
       FLOOR(TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) / x.months) - 1 AS periods_skipped,
       (FLOOR(TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) / x.months) - 1) * x.amount AS amount_not_billed,
       (SELECT GROUP_CONCAT(DISTINCT i.status ORDER BY i.status SEPARATOR ', ')
        FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid
        WHERE it.type = 'Hosting' AND it.relid = x.item_id AND it.duedate > x.paid_period AND it.duedate < x.nextduedate) AS skipped_invoices,
       (SELECT COUNT(*)
        FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid AND i.userid = x.userid AND i.status = 'Paid'
        WHERE it.type = '' AND x.domain <> '' AND i.duedate > x.paid_period AND LOCATE(x.domain, it.description) > 0) AS paid_custom_lines
FROM (
  SELECT h.id AS item_id, h.userid, h.domain, h.amount, h.nextduedate, l.paid_period,
         CASE h.billingcycle WHEN 'Monthly' THEN 1 WHEN 'Quarterly' THEN 3 WHEN 'Semi-Annually' THEN 6 WHEN 'Annually' THEN 12 WHEN 'Biennially' THEN 24 WHEN 'Triennially' THEN 36 END AS months
  FROM tblhosting h
  JOIN (
    SELECT it.relid, MAX(it.duedate) AS paid_period
    FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid AND i.status = 'Paid'
    WHERE it.type = 'Hosting' AND it.duedate > '1000-01-01'
    GROUP BY it.relid
  ) l ON l.relid = h.id
  LEFT JOIN tblproducts p ON p.id = h.packageid
  WHERE h.domainstatus IN ('Active', 'Suspended') AND h.amount > 0
    AND NOT (COALESCE(p.proratabilling, 0) = 1 AND l.paid_period <= h.regdate) -- a prorated first invoice can cover more than one cycle
    AND NOT EXISTS (SELECT 1 FROM tblupgrades u WHERE u.type = 'package' AND u.relid = h.id AND u.date >= l.paid_period)
) x
WHERE FLOOR(TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) / x.months) > 1
ORDER BY amount_not_billed DESC, x.item_id;
