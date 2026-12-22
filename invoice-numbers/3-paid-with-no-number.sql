-- Sequential Paid Invoice Numbering is on, and these invoices were paid after the first numbered one but carry no number.
-- Read only. Run on a copy of the database.
SELECT i.id, i.userid, i.date, i.datepaid, i.total
FROM tblinvoices i
JOIN (SELECT MIN(datepaid) AS first_paid FROM tblinvoices WHERE status = 'Paid' AND invoicenum <> '') f
WHERE i.status = 'Paid' AND i.invoicenum = '' AND i.total > 0
  AND i.datepaid > f.first_paid
  AND EXISTS (SELECT 1 FROM tblconfiguration c
              WHERE c.setting = 'SequentialInvoiceNumbering' AND c.value NOT IN ('', '0'))
ORDER BY i.datepaid DESC;
