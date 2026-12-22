-- Invoices still marked Paid although every payment on them went back to the client (refund or chargeback): the service runs as if paid.
-- A partial refund, or a refund followed by a new payment, is not listed.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.total,
       SUM(a.amountin) AS received, SUM(a.amountout) AS given_back,
       MAX(CASE WHEN a.amountout > 0 THEN a.date END) AS last_refund
FROM tblinvoices i
JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit')
WHERE i.status = 'Paid' AND i.total > 0
GROUP BY i.id, i.userid, i.total
HAVING given_back > 0 AND received - given_back <= 0.01
ORDER BY last_refund DESC, i.id;
