-- Active services whose last paid period was refunded or charged back in full, and whose next due date still sits after that period.
-- WHMCS suspends by due date, not by invoice status, so the client keeps the service until next_due_date without paying.
-- A service with another paid invoice for the same period or a later one is not listed.
-- maybe_replaced_by = a later paid invoice of the same client with the same total. Open it first: someone may have refunded and billed again by hand.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, p.name AS product, h.domain, r.id AS invoice_id, r.status AS invoice_status,
       ii.amount AS refunded_line, DATE(r.last_refund) AS refunded_on, ii.duedate AS period_starts, h.billingcycle,
       CASE WHEN h.billingcycle <> 'One Time' THEN h.nextduedate END AS next_due_date,
       (SELECT MIN(x.id) FROM tblinvoices x WHERE x.userid = r.userid AND x.id > r.id AND x.total = r.total AND x.status = 'Paid') AS maybe_replaced_by
FROM tblinvoiceitems ii
JOIN (
  SELECT i.id, i.userid, i.status, i.total, MAX(CASE WHEN a.amountout > 0 THEN a.date END) AS last_refund
  FROM tblinvoices i
  LEFT JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit')
  GROUP BY i.id, i.userid, i.status, i.total, i.credit
  HAVING i.status = 'Refunded' OR (i.credit = 0 AND SUM(a.amountout) > 0 AND SUM(a.amountin) - SUM(a.amountout) <= 0.01)
) r ON r.id = ii.invoiceid
JOIN tblhosting h ON h.id = ii.relid
LEFT JOIN tblproducts p ON p.id = h.packageid
WHERE ii.type = 'Hosting' AND ii.amount > 0 AND h.domainstatus = 'Active'
  AND (h.billingcycle = 'One Time' OR h.nextduedate > ii.duedate)
  AND NOT EXISTS (
    SELECT 1 FROM tblinvoiceitems n JOIN tblinvoices p ON p.id = n.invoiceid
    WHERE n.type = 'Hosting' AND n.relid = h.id AND n.invoiceid <> ii.invoiceid AND n.duedate >= ii.duedate AND p.status = 'Paid')
ORDER BY r.last_refund DESC, r.id, h.id;
