-- Query 4 needs one overdue notice on, query 1 lists the install that has none.
UPDATE tblconfiguration SET value = '0' WHERE setting IN ('SendInvoiceReminderDays', 'SendSecondOverdueInvoiceReminder');
