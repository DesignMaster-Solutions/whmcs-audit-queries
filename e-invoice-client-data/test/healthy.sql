-- Tax Support off, and the one client left is exempt with no Tax ID: nothing to list.
UPDATE tblconfiguration SET value = '' WHERE setting = 'TaxEnabled';
DELETE FROM tblclients WHERE id <> 30;
