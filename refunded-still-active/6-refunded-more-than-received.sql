-- Invoices with more money given back than ever came in: usually one refund recorded twice, or a refund and a chargeback of the same payment.
-- WHMCS 9 credit and debit notes (empty gateway) are not money and are left out.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.status, i.total, SUM(a.amountin) AS received, SUM(a.amountout) AS given_back,
       SUM(a.amountout) - SUM(a.amountin) AS too_much, SUM(a.amountout > 0) AS refunds, DATE(MAX(CASE WHEN a.amountout > 0 THEN a.date END)) AS last_refund
FROM tblinvoices i
JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit')
GROUP BY i.id, i.userid, i.status, i.total
HAVING too_much > 0.01
ORDER BY too_much DESC, i.id;
