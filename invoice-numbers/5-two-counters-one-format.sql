-- Both numberings are on with the same format: an invoice gets a number when it is created and another when it is paid,
-- from two counters that print the same thing. A paid invoice can end up with the number of somebody else's open one.
-- Read only. Run on a copy of the database.
SELECT cf.value AS custom_format, cn.value AS custom_next, pf.value AS paid_format, pn.value AS paid_next
FROM tblconfiguration c
JOIN tblconfiguration p ON p.setting = 'SequentialInvoiceNumbering' AND p.value NOT IN ('', '0')
JOIN tblconfiguration cf ON cf.setting = 'TaxCustomInvoiceNumberFormat'
JOIN tblconfiguration pf ON pf.setting = 'SequentialInvoiceNumberFormat' AND pf.value = cf.value
LEFT JOIN tblconfiguration cn ON cn.setting = 'TaxNextCustomInvoiceNumber'
LEFT JOIN tblconfiguration pn ON pn.setting = 'SequentialInvoiceNumberValue'
WHERE c.setting = 'TaxCustomInvoiceNumbering' AND c.value NOT IN ('', '0');
