-- Overdue invoices the client's own account credit already covers, applied oldest first like WHMCS does.
-- WHMCS spends credit only when an invoice is created or the client clicks Apply Credit, so credit added later sits there while the client is chased.
-- balance = total less payments and WHMCS 9 credit notes, plus its late fee notes. total already has older credit taken off.
-- Read only. Run on a copy of the database.
SELECT client_id, invoice_id, duedate, balance, credit, credit_used
FROM (
  SELECT b.*, SUM(balance) OVER (PARTITION BY client_id ORDER BY duedate, invoice_id) AS credit_used
  FROM (
    SELECT i.userid AS client_id, i.id AS invoice_id, i.duedate, c.credit,
           i.total - COALESCE(SUM(IF(a.gateway <> 'credit', a.amountin - a.amountout, 0)), 0) AS balance
    FROM tblinvoices i
    JOIN tblclients c ON c.id = i.userid
    LEFT JOIN tblaccounts a ON a.invoiceid = i.id
    WHERE i.status IN ('Unpaid', 'Payment Pending', 'Overdue') AND i.total > 0
      AND i.duedate > '1970-01-01' AND i.duedate < CURDATE() AND c.credit > 0
    GROUP BY i.id, i.userid, i.duedate, c.credit, i.total
  ) AS b
  WHERE balance > 0.01
) AS w
WHERE credit_used <= credit + 0.01
ORDER BY client_id, duedate, invoice_id;
