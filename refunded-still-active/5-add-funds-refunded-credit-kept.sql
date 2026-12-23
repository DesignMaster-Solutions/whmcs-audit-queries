-- Add Funds invoices refunded or charged back in full while the client still has credit and nobody took the deposit off the balance.
-- at_risk = the part of the refunded deposit the client can still spend today.
-- Read only. Run on a copy of the database.
SELECT c.id AS client_id, r.id AS invoice_id, r.status AS invoice_status, ii.amount AS deposit, DATE(r.last_refund) AS refunded_on,
       c.credit AS balance_now, LEAST(ii.amount, c.credit) AS at_risk
FROM tblinvoiceitems ii
JOIN (
  SELECT i.id, i.status, MAX(CASE WHEN a.amountout > 0 THEN a.date END) AS last_refund
  FROM tblinvoices i
  LEFT JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit')
  GROUP BY i.id, i.status, i.credit
  HAVING i.status = 'Refunded' OR (i.credit = 0 AND SUM(a.amountout) > 0 AND SUM(a.amountin) - SUM(a.amountout) <= 0.01)
) r ON r.id = ii.invoiceid
JOIN tblinvoices v ON v.id = r.id
JOIN tblclients c ON c.id = v.userid
WHERE ii.type = 'AddFunds' AND c.credit > 0
  AND NOT EXISTS (SELECT 1 FROM tblcredit t WHERE t.clientid = c.id AND t.amount = -ii.amount AND t.date >= DATE(r.last_refund))
ORDER BY at_risk DESC, r.id;
