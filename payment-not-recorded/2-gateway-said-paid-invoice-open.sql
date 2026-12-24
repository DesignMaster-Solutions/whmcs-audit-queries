-- Open invoices the gateway log calls paid: a success entry names the invoice, and no payment is booked on it.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.status, i.duedate, i.total, g.gateway, g.result,
       MAX(g.date) AS logged_on, MAX(g.id) AS log_id
FROM tblinvoices i
JOIN tblgatewaylog g ON g.date >= i.date
 AND (g.result LIKE 'Success%' OR g.result LIKE 'Completed%' OR g.result LIKE 'Approved%' OR g.result LIKE 'Paid%')
 AND g.data LIKE CONCAT('%=> ', i.id, '%')
 AND g.data REGEXP CONCAT('(invoice|order|custom|reference)[^=>\n]*=> ', i.id, '([^0-9.]|$)')
WHERE i.status IN ('Unpaid', 'Payment Pending', 'Collections') AND i.total > 0
  AND NOT EXISTS (SELECT 1 FROM tblaccounts a WHERE a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit') AND a.amountin > 0)
GROUP BY i.id, i.userid, i.status, i.duedate, i.total, g.gateway, g.result
ORDER BY i.duedate, i.id, g.gateway, g.result;
