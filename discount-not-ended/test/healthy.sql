-- Same install after the prices were set back, the extra discounts were cancelled and the attached codes were recalculated.
UPDATE tblhosting SET amount = 10 WHERE id IN (101, 102, 201, 202);
UPDATE tblinvoices SET status = 'Cancelled' WHERE id IN (SELECT invoiceid FROM (SELECT invoiceid FROM tblinvoiceitems WHERE relid IN (204, 210, 301, 302, 303) AND type = 'PromoHosting') x);
UPDATE tblhosting SET amount = 8 WHERE id IN (401, 412);
UPDATE tblhosting SET amount = 996 WHERE id = 402;
