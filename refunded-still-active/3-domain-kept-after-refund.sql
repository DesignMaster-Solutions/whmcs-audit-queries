-- Active domains whose registration, transfer or renewal was refunded or charged back in full.
-- A payment reversal does nothing to a domain, so WHMCS will not bill it again before next_due_date.
-- maybe_replaced_by = a later paid invoice of the same client with the same total. Open it first: someone may have refunded and billed again by hand.
-- Read only. Run on a copy of the database.
SELECT d.id AS domain_id, d.userid AS client_id, d.domain, ii.type AS paid_for, r.id AS invoice_id, r.status AS invoice_status,
       ii.amount AS refunded_line, DATE(r.last_refund) AS refunded_on, d.registrar, d.expirydate AS expires, d.nextduedate AS next_due_date,
       (SELECT MIN(x.id) FROM tblinvoices x WHERE x.userid = r.userid AND x.id > r.id AND x.total = r.total AND x.status = 'Paid') AS maybe_replaced_by
FROM tblinvoiceitems ii
JOIN (
  SELECT i.id, i.userid, i.status, i.total, MAX(CASE WHEN a.amountout > 0 THEN a.date END) AS last_refund
  FROM tblinvoices i
  LEFT JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit')
  GROUP BY i.id, i.userid, i.status, i.total, i.credit
  HAVING i.status = 'Refunded' OR (i.credit = 0 AND SUM(a.amountout) > 0 AND SUM(a.amountin) - SUM(a.amountout) <= 0.01)
) r ON r.id = ii.invoiceid
JOIN tbldomains d ON d.id = ii.relid
WHERE ii.type IN ('DomainRegister', 'DomainTransfer', 'Domain') AND ii.amount > 0 AND d.status = 'Active' AND d.nextduedate > ii.duedate
  AND NOT EXISTS (
    SELECT 1 FROM tblinvoiceitems n JOIN tblinvoices p ON p.id = n.invoiceid
    WHERE n.type IN ('DomainRegister', 'DomainTransfer', 'Domain') AND n.relid = d.id AND n.invoiceid <> ii.invoiceid AND n.duedate >= ii.duedate AND p.status = 'Paid')
ORDER BY r.last_refund DESC, r.id, d.id;
