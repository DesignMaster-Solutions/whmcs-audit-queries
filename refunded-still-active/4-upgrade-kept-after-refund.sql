-- Product upgrades that were refunded or charged back in full while the service is still active on the bigger plan.
-- Not listed once the client has paid a renewal dated after the upgrade.
-- Read only. Run on a copy of the database.
SELECT u.id AS upgrade_id, h.id AS service_id, h.userid AS client_id, h.domain, o.name AS old_product, p.name AS product_now,
       r.id AS invoice_id, r.status AS invoice_status, ii.amount AS refunded_line, DATE(r.last_refund) AS refunded_on, u.date AS upgraded_on, h.nextduedate AS next_due_date
FROM tblinvoiceitems ii
JOIN (
  SELECT i.id, i.status, MAX(CASE WHEN a.amountout > 0 THEN a.date END) AS last_refund
  FROM tblinvoices i
  LEFT JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit')
  GROUP BY i.id, i.status, i.credit
  HAVING i.status = 'Refunded' OR (i.credit = 0 AND SUM(a.amountout) > 0 AND SUM(a.amountin) - SUM(a.amountout) <= 0.01)
) r ON r.id = ii.invoiceid
JOIN tblupgrades u ON u.id = ii.relid AND u.type = 'package' AND u.status = 'Completed'
JOIN tblhosting h ON h.id = u.relid AND h.packageid = CAST(SUBSTRING_INDEX(u.newvalue, ',', 1) AS UNSIGNED)
LEFT JOIN tblproducts o ON o.id = CAST(u.originalvalue AS UNSIGNED)
LEFT JOIN tblproducts p ON p.id = h.packageid
WHERE ii.type = 'Upgrade' AND ii.amount > 0 AND h.domainstatus = 'Active'
  AND NOT EXISTS (
    SELECT 1 FROM tblinvoiceitems n JOIN tblinvoices v ON v.id = n.invoiceid
    WHERE n.type = 'Hosting' AND n.relid = h.id AND n.duedate > u.date AND v.status = 'Paid')
ORDER BY r.last_refund DESC, r.id, u.id;
