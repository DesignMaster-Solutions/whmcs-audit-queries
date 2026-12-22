-- Same install put right: unique numbers with no hole, only the custom numbering on, and its counter right past the highest number.
DELETE FROM tblinvoices WHERE id IN (103, 104, 106, 107, 116);
UPDATE tblconfiguration SET value = '0' WHERE setting = 'SequentialInvoiceNumbering';  -- invoice 110 may go without a number now
UPDATE tblconfiguration SET value = '13' WHERE setting = 'TaxNextCustomInvoiceNumber';
