-- The missing periods were invoiced and paid, the open ones have an invoice, and no payment was recorded twice: every query must return nothing.
SET @d = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-10') AS DATE);
INSERT INTO tblinvoices VALUES (900, 0, 'Paid', NULL, 0), (901, 0, 'Unpaid', NULL, 0);
INSERT INTO tblinvoiceitems (id, invoiceid, type, relid, description, amount, duedate) VALUES
 (0, 900, 'Hosting', 1, '', 10, '2020-04-15'), (0, 900, 'Hosting', 2, '', 100, '2021-03-01'), (0, 900, 'Hosting', 3, '', 30, '2020-04-10'), (0, 900, 'Hosting', 4, '', 60, '2020-07-10'),
 (0, 900, 'Hosting', 5, '', 200, '2018-01-10'), (0, 900, 'Hosting', 6, '', 300, '2017-01-10'), (0, 900, 'Hosting', 11, '', 10, '2020-02-15'), (0, 900, 'Hosting', 13, '', 10, '2020-02-15'), (0, 900, 'Hosting', 16, '', 10, '2020-02-15'),
 (0, 900, 'Hosting', 31, '', 60, @d - INTERVAL 6 MONTH), (0, 900, 'Hosting', 32, '', 10, @d - INTERVAL 5 MONTH), (0, 900, 'Hosting', 32, '', 10, @d - INTERVAL 4 MONTH),
 (0, 900, 'Hosting', 33, '', 10, CURDATE() - INTERVAL 2 YEAR - INTERVAL 1 MONTH),
 (0, 900, 'Hosting', 40, '', 10, @d - INTERVAL 4 MONTH), (0, 900, 'Hosting', 43, '', 10, @d - INTERVAL 12 MONTH), (0, 900, 'Hosting', 44, '', 10, @d - INTERVAL 24 MONTH),
 (0, 900, 'Hosting', 45, '', 10, @d - INTERVAL 47 MONTH), (0, 900, 'Hosting', 46, '', 10, @d - INTERVAL 48 MONTH),
 (0, 900, 'Addon', 1, '', 5, '2020-03-15'), (0, 900, 'Addon', 2, '', 50, '2021-03-01'), (0, 900, 'Addon', 3, '', 15, '2020-04-10'), (0, 900, 'Addon', 4, '', 25, '2020-07-10'), (0, 900, 'Addon', 5, '', 80, '2018-01-10'), (0, 900, 'Addon', 10, '', 90, '2017-01-10'),
 (0, 900, 'Domain', 1, '', 15, '2021-06-01'), (0, 900, 'Domain', 2, '', 20, '2018-06-01'), (0, 900, 'Domain', 3, '', 10, '2019-06-01'), (0, 900, 'Domain', 12, '', 10, '2017-06-01'),
 (0, 901, 'Hosting', 52, '', 10, CURDATE() + INTERVAL 5 DAY), (0, 901, 'Hosting', 53, '', 10, CURDATE() + INTERVAL 6 DAY), (0, 901, 'Addon', 21, '', 5, CURDATE() + INTERVAL 5 DAY);
UPDATE tblinvoices SET status = 'Unpaid' WHERE id IN (501, 511, 506, 508);
-- Paid up to today; the date itself does not matter to query 7.
INSERT INTO tblinvoiceitems (id, invoiceid, type, relid, description, amount, duedate) SELECT 0, 900, 'Hosting', id, '', amount, CURDATE() FROM tblhosting WHERE id BETWEEN 71 AND 76;
DELETE l FROM tblactivitylog l JOIN tblactivitylog f ON f.description = l.description AND f.id < l.id;
