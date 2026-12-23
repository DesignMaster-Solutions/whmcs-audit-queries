-- Active add-ons whose last paid period was refunded or charged back in full, and whose next due date still sits after that period.
-- service_status shows whether the service it belongs to is still there.
-- maybe_replaced_by = a later paid invoice of the same client with the same total. Open it first: someone may have refunded and billed again by hand.
-- Read only. Run on a copy of the database.
SELECT ha.id AS addon_id, h.userid AS client_id, COALESCE(NULLIF(ha.name, ''), d.name) AS addon, h.id AS service_id, h.domainstatus AS service_status,
       r.id AS invoice_id, r.status AS invoice_status, ii.amount AS refunded_line, DATE(r.last_refund) AS refunded_on, ii.duedate AS period_starts,
       CASE WHEN ha.billingcycle <> 'One Time' THEN ha.nextduedate END AS next_due_date,
       (SELECT MIN(x.id) FROM tblinvoices x WHERE x.userid = r.userid AND x.id > r.id AND x.total = r.total AND x.status = 'Paid') AS maybe_replaced_by
FROM tblinvoiceitems ii
JOIN (
  SELECT i.id, i.userid, i.status, i.total, MAX(CASE WHEN a.amountout > 0 THEN a.date END) AS last_refund
  FROM tblinvoices i
  LEFT JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit')
  GROUP BY i.id, i.userid, i.status, i.total, i.credit
  HAVING i.status = 'Refunded' OR (i.credit = 0 AND SUM(a.amountout) > 0 AND SUM(a.amountin) - SUM(a.amountout) <= 0.01)
) r ON r.id = ii.invoiceid
JOIN tblhostingaddons ha ON ha.id = ii.relid
LEFT JOIN tbladdons d ON d.id = ha.addonid
LEFT JOIN tblhosting h ON h.id = ha.hostingid
WHERE ii.type = 'Addon' AND ii.amount > 0 AND ha.status = 'Active'
  AND (ha.billingcycle = 'One Time' OR ha.nextduedate > ii.duedate)
  AND NOT EXISTS (
    SELECT 1 FROM tblinvoiceitems n JOIN tblinvoices p ON p.id = n.invoiceid
    WHERE n.type = 'Addon' AND n.relid = ha.id AND n.invoiceid <> ii.invoiceid AND n.duedate >= ii.duedate AND p.status = 'Paid')
ORDER BY r.last_refund DESC, r.id, ha.id;
