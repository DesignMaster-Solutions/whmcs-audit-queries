-- Same install after the leftovers were sorted out: every query must return nothing.
UPDATE tblupgrades SET status = 'Completed', paid = 'Y' WHERE status = 'Pending';
UPDATE tblupgrades SET paid = 'Y' WHERE paid = 'N';
UPDATE tblhosting SET packageid = 2 WHERE id IN (1, 18, 19, 20, 21);
UPDATE tblhosting SET packageid = 3 WHERE id IN (6, 11);
UPDATE tblhosting h JOIN tblclients c ON c.id = h.userid JOIN tblpricing r ON r.type = 'product' AND r.relid = h.packageid AND r.currency = c.currency
SET h.amount = GREATEST(h.qty, 1) * CASE h.billingcycle WHEN 'Monthly' THEN r.monthly WHEN 'Quarterly' THEN r.quarterly WHEN 'Annually' THEN r.annually ELSE r.semiannually END
WHERE h.id <> 16;
INSERT INTO tblactivitylog VALUES
 (20, '2026-02-01 09:00:00', 'Module Change Package Successful - Service ID: 28'),
 (21, '2026-02-01 09:00:01', 'Module Change Package Successful - Addon ID: 4');
