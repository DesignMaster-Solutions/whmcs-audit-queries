-- One invoice number carried by more than one invoice. Drafts are left out, cancelled and refunded invoices count: the client may hold the PDF.
-- Read only. Run on a copy of the database.
SELECT i.invoicenum, COUNT(*) AS invoices, COUNT(DISTINCT i.userid) AS clients,
       GROUP_CONCAT(CONCAT(i.id, ' ', i.status) ORDER BY i.id SEPARATOR ', ') AS invoice_ids
FROM tblinvoices i
WHERE i.invoicenum <> '' AND i.status <> 'Draft'
GROUP BY i.invoicenum
HAVING COUNT(*) > 1
ORDER BY MAX(i.id) DESC;
