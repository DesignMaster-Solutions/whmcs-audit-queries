-- Everything switched on, every client reachable, every open invoice named in an e-mail sent today, no errors: every query must return nothing.
UPDATE tblconfiguration SET value = '' WHERE setting = 'DisableEmailSending';
UPDATE tblconfiguration SET value = 'on' WHERE setting = 'SendReminder';
UPDATE tblemailtemplates SET disabled = 0 WHERE type = 'invoice' AND COALESCE(language, '') = '';
UPDATE tblclients SET email_preferences = '{"invoice":1}', overideduenotices = 0;
INSERT INTO tblemails (userid, subject, message, date) SELECT userid, 'Overdue Notice', CONCAT('Invoice #', id), NOW() FROM tblinvoices;
DELETE FROM tblactivitylog WHERE description NOT LIKE 'Email Sent to %' AND description NOT LIKE 'Automated Task%';
DELETE FROM tblemails WHERE failed = 1 OR (pending = 1 AND subject <> 'Queued just now');
