-- Not a list of problems: the settings that decide what happens when a 0.00 domain comes up for renewal.
-- FreeDomainAutoRenewRequiresProduct on = a 0.00 domain with no active service is not renewed and can expire.
-- DomainSyncNextDueDate on = the due date follows the registrar expiry. Read only. Run on a copy of the database.
SELECT setting, value
FROM tblconfiguration
WHERE setting IN ('FreeDomainAutoRenewRequiresProduct', 'DomainSyncNextDueDate', 'FreeDomainReminders')
ORDER BY setting;
