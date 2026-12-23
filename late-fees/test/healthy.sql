-- Same install with late fees turned off and the broken invoices gone: every query must return nothing.
UPDATE tblconfiguration SET value = '0.00' WHERE setting = 'InvoiceLateFeeAmount';
DELETE FROM tblinvoices WHERE id IN (101, 102, 104, 201, 202, 206, 301, 304, 307, 401, 402);
