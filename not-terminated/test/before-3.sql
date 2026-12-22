-- Query 3 only speaks when Enable Termination is off.
UPDATE tblconfiguration SET value = '' WHERE setting = 'AutoTermination';
