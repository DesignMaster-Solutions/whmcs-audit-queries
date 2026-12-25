-- Active clients marked Tax Exempt with no usable Tax ID: you bill them without tax and the invoice cannot say why.
-- A reverse charge e-invoice is refused without the buyer's VAT or registration number (rule BR-AE-02), an intra-community one without the VAT number (BR-IC-02).
-- billed_without_tax = invoices of the last 13 months with no tax on them. Mass Payment and Add Funds invoices are left out.
-- Lists nothing when Tax Support is off. Read only. Run on a copy of the database.
SELECT c.id AS client_id, TRIM(CONCAT(c.firstname, ' ', c.lastname)) AS name, c.companyname, c.country, c.tax_id,
       SUM(i.subtotal) AS billed_without_tax, cur.code AS currency, MAX(i.date) AS last_invoice
FROM tblclients c
JOIN tblcurrencies cur ON cur.id = c.currency
JOIN tblinvoices i ON i.userid = c.id AND i.status NOT IN ('Draft', 'Cancelled') AND i.subtotal > 0 AND i.tax + i.tax2 = 0
                  AND i.date >= CURDATE() - INTERVAL 13 MONTH
WHERE c.status = 'Active' AND c.taxexempt = 1
  AND (TRIM(c.tax_id) NOT REGEXP '^[A-Za-z0-9 ./-]{5,20}$' OR c.tax_id NOT REGEXP '[1-9]')
  AND EXISTS (SELECT 1 FROM tblconfiguration s WHERE s.setting = 'TaxEnabled' AND s.value = 'on')
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems it WHERE it.invoiceid = i.id AND it.type IN ('Invoice', 'AddFunds'))
GROUP BY c.id, c.firstname, c.lastname, c.companyname, c.country, c.tax_id, cur.code
ORDER BY cur.code, billed_without_tax DESC, c.id;
