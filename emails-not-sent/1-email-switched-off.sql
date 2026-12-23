-- Settings and templates that stop WHMCS from sending invoice e-mails to everybody.
-- Only the default-language template is read. A template that was deleted does not show up here.
-- Read only. Run on a copy of the database.
SELECT x.switched_off, x.where_to_fix
FROM (
  SELECT 1 AS position, 'Disable Email Sending is on: nothing is sent' AS switched_off, 'General Settings > Mail' AS where_to_fix
  FROM tblconfiguration WHERE setting = 'DisableEmailSending' AND value NOT IN ('', '0', 'off')
  UNION ALL
  SELECT 2, 'Payment Reminder Emails is off', 'Automation Settings > Billing Settings'
  FROM tblconfiguration WHERE setting = 'SendReminder' AND value <> 'on'
  UNION ALL
  SELECT 3, 'Invoice Unpaid Reminder is 0 or empty', 'Automation Settings > Billing Settings'
  FROM tblconfiguration WHERE setting = 'SendInvoiceReminderDays' AND value IN ('', '0')
  UNION ALL
  SELECT 4, 'All three overdue notices are 0 or empty', 'Automation Settings > Billing Settings'
  FROM (SELECT COUNT(*) AS notices_on FROM tblconfiguration
        WHERE setting IN ('SendFirstOverdueInvoiceReminder', 'SendSecondOverdueInvoiceReminder', 'SendThirdOverdueInvoiceReminder')
          AND value NOT IN ('', '0')) o
  WHERE o.notices_on = 0
  UNION ALL
  SELECT 5, CONCAT('Template disabled: ', name), 'System Settings > Email Templates'
  FROM tblemailtemplates WHERE type = 'invoice' AND disabled = 1 AND COALESCE(language, '') = ''
) x
ORDER BY x.position, x.switched_off;
