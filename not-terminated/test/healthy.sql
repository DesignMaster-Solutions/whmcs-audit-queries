-- Same install after the leftovers were terminated, with Enable Termination now off: every query must return nothing.
-- Service 4 stays Active and overdue on purpose: with the switch off, that is not a missed termination.
INSERT INTO tblactivitylog (id, date, description) VALUES
 (20, '2026-01-20 09:00:00', 'Module Terminate Successful - Service ID: 1'),
 (21, '2026-01-20 09:00:01', 'Module Terminate Successful - Service ID: 10'),
 (22, '2026-01-20 09:00:02', 'Module Terminate Successful - Addon ID: 1'),
 (23, '2026-01-20 09:00:03', 'Module Terminate Successful - Addon ID: 4');
UPDATE tblconfiguration SET value = '' WHERE setting = 'AutoTermination';
UPDATE tblhosting SET domainstatus = 'Terminated' WHERE id IN (1, 2, 5, 6, 13, 15);
UPDATE tblhostingaddons SET status = 'Terminated' WHERE id IN (1, 2);
