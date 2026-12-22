-- Invoices WHMCS 9 closed with a credit note instead of a payment. The Mark Paid button does this: it writes a credit note for the balance.
-- received = payments plus the client's own credit. credit_note = the part no money covers. If the client did pay you, the income reports miss it.
-- Invoices with a refund are left out (WHMCS writes a note for those too). On WHMCS 8 this returns nothing.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id,
       CASE WHEN i.datepaid > '1971-01-01' THEN i.datepaid END AS marked_paid_on, i.total,
       SUM(CASE WHEN a.gateway = '' AND a.description LIKE 'Applied Credit Note%' AND a.description NOT LIKE '%funded by Client Credit%' THEN 0 ELSE a.amountin END) AS received,
       SUM(CASE WHEN a.gateway = '' AND a.description LIKE 'Applied Credit Note%' AND a.description NOT LIKE '%funded by Client Credit%' THEN a.amountin ELSE 0 END) AS credit_note
FROM tblinvoices i
JOIN tblaccounts a ON a.invoiceid = i.id
WHERE i.status = 'Paid'
GROUP BY i.id, i.userid, i.datepaid, i.total
HAVING credit_note > 0 AND received < i.total - 0.01 AND SUM(CASE WHEN a.gateway <> '' THEN a.amountout ELSE 0 END) = 0
ORDER BY i.id DESC;
