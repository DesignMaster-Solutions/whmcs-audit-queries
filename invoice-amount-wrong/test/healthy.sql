-- The open invoices were reissued at today's price and tax rate, and every total was recalculated: every query must return nothing.
UPDATE tblinvoiceitems it JOIN tblhosting h ON h.id = it.relid SET it.amount = h.amount WHERE it.type = 'Hosting' AND h.id IN (1, 2, 11, 12, 13);
DELETE FROM tblinvoiceitems WHERE type = 'PromoHosting' AND relid = 4;
UPDATE tblinvoiceitems it JOIN tblhostingaddons a ON a.id = it.relid SET it.amount = a.recurring WHERE it.type = 'Addon';
UPDATE tblinvoiceitems it JOIN tbldomains d ON d.id = it.relid SET it.amount = d.recurringamount WHERE it.type = 'Domain' AND d.id <> 6;
DELETE FROM tblinvoiceitems WHERE type = 'PromoDomain' AND relid = 13;
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, taxed) VALUES (62, '', 0, 30, 0), (115, '', 0, 30, 1);
UPDATE tblinvoices SET taxrate = 20 WHERE taxrate > 0;
UPDATE tblinvoices SET taxrate = 20 WHERE id = 104;
UPDATE tblinvoices SET taxrate2 = 5 WHERE taxrate2 > 0;
UPDATE tblinvoices i JOIN (SELECT invoiceid, SUM(amount) AS s, SUM(amount * taxed) AS t FROM tblinvoiceitems GROUP BY invoiceid) l ON l.invoiceid = i.id
SET i.subtotal = l.s, i.tax = l.t * i.taxrate / 100, i.tax2 = l.t * i.taxrate2 / 100;
UPDATE tblinvoices SET total = subtotal + tax + tax2 - credit;
