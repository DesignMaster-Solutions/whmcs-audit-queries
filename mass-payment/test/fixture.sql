-- Synthetic data. Only the columns the queries read. Mass payment invoices are numbered from 900, their originals from 100.
-- total already has client credit taken off (WHMCS 8 and earlier). WHMCS 9 writes credit and late fees as notes in tblaccounts, gateway ''.
CREATE TABLE tblclients (id INT PRIMARY KEY, credit DECIMAL(16,2));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20), date DATE, duedate DATE, datepaid DATETIME NULL,
  subtotal DECIMAL(16,2), tax DECIMAL(16,2) DEFAULT 0, tax2 DECIMAL(16,2) DEFAULT 0, credit DECIMAL(16,2) DEFAULT 0, total DECIMAL(16,2));
CREATE TABLE tblinvoiceitems (id INT PRIMARY KEY AUTO_INCREMENT, invoiceid INT, type VARCHAR(30), relid INT, amount DECIMAL(16,2));
CREATE TABLE tblaccounts (id INT PRIMARY KEY AUTO_INCREMENT, invoiceid INT, gateway VARCHAR(30), description VARCHAR(120), amountin DECIMAL(16,2) DEFAULT 0, amountout DECIMAL(16,2) DEFAULT 0);
CREATE TABLE tblcredit (id INT PRIMARY KEY AUTO_INCREMENT, clientid INT, description TEXT, amount DECIMAL(16,2));

INSERT INTO tblclients VALUES (1, 0), (2, 0), (3, 0), (4, 0), (5, 50), (6, 8), (7, 0), (8, 100), (9, 40), (10, 25), (11, 30), (12, 60), (13, 0.01);

-- Queries 1, 2 and 6: open mass payment invoices
INSERT INTO tblinvoices (id, userid, status, date, duedate, subtotal, total) VALUES
 (101, 1, 'Paid',            '2026-01-01', '2026-01-10', 10, 10),   -- paid directly while 901 stayed open
 (102, 1, 'Paid',            '2026-01-01', '2026-01-10', 20, 20),
 (103, 1, 'Unpaid',          '2026-01-01', '2026-01-11', 30, 30),   -- still open, on 902 with a cancelled one
 (104, 1, 'Cancelled',       '2026-01-01', '2026-01-10', 40, 40),
 (105, 1, 'Refunded',        '2026-01-01', '2026-01-10', 15, 15),
 (106, 1, 'Payment Pending', '2026-01-01', '2026-01-12', 16, 16),
 (107, 1, 'Overdue',         '2026-01-01', '2026-01-09', 17, 17),
 (108, 1, 'Collections',     '2026-01-01', '2026-01-09', 18, 18),
 (109, 2, 'Unpaid',          '2026-02-01', '2026-02-10', 50, 50),   -- on three open mass invoices: query 2
 (110, 2, 'Unpaid',          '2026-02-01', '2026-02-05', 60, 60),   -- on two open and one cancelled: query 2
 (111, 2, 'Unpaid',          '2026-02-01', '2026-02-10', 70, 70),   -- on one open and one cancelled: healthy
 (112, 3, 'Unpaid',          '2026-03-01', '2026-03-10', 100, 100), -- WHMCS 9 late fee after 920 was made: query 6
 (113, 3, 'Unpaid',          '2026-03-01', '2026-03-10', 100, 100), -- part payment after 920 was made: query 6
 (114, 3, 'Unpaid',          '2026-03-01', '2026-03-10', 100, 60),  -- 40 of credit applied before 920, line says 60: healthy
 (115, 3, 'Unpaid',          '2026-03-01', '2026-03-10', 100, 100.01), -- one cent apart: healthy
 (116, 3, 'Unpaid',          '2026-03-01', '2026-03-10', 100, 100), -- WHMCS 9 credit note before 920, line says 75: healthy
 (117, 3, 'Payment Pending', '2026-03-01', '2026-03-10', 80, 80),   -- line says 70: query 6
 (118, 3, 'Overdue',         '2026-03-01', '2026-03-10', 80, 80),   -- line says 70: query 6
 (119, 3, 'Collections',     '2026-03-01', '2026-03-10', 80, 80);   -- line says 70: query 6
INSERT INTO tblinvoices (id, userid, status, date, duedate, subtotal, total) VALUES
 (901, 1, 'Unpaid',          '2026-01-05', '2026-01-05', 30, 30),   -- both originals paid: query 1, nothing owed
 (902, 1, 'Payment Pending', '2026-01-04', '2026-01-04', 85, 85),   -- one cancelled, one refunded, one open: query 1
 (903, 1, 'Overdue',         '2026-01-04', '2026-01-04', 99, 99),   -- original deleted, three others open: query 1
 (904, 1, 'Collections',     '2026-01-03', '2026-01-03', 10, 10),   -- query 1
 (905, 1, 'Cancelled',       '2026-01-05', '2026-01-05', 30, 30),   -- cancelled like it should be: healthy
 (910, 2, 'Unpaid',          '2026-02-02', '2026-02-02', 110, 110), (911, 2, 'Payment Pending', '2026-02-02', '2026-02-02', 110, 110),
 (912, 2, 'Overdue',         '2026-02-03', '2026-02-03', 120, 120), (913, 2, 'Cancelled', '2026-02-03', '2026-02-03', 130, 130),
 (920, 3, 'Unpaid',          '2026-03-05', '2026-03-05', 435, 435), (921, 3, 'Payment Pending', '2026-03-05', '2026-03-05', 70, 70),
 (922, 3, 'Overdue',         '2026-03-05', '2026-03-05', 70, 70),   (923, 3, 'Collections', '2026-03-05', '2026-03-05', 70, 70),
 (924, 3, 'Cancelled',       '2026-03-05', '2026-03-05', 1, 1),
 (930, 1, 'Unpaid',          '2026-01-05', '2026-01-05', 5, 5);     -- ordinary invoice whose service has the ID of a paid invoice: healthy
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (901, 'Invoice', 101, 10), (901, 'Invoice', 102, 20),
 (902, 'Invoice', 104, 40), (902, 'Invoice', 105, 15), (902, 'Invoice', 103, 30),
 (903, 'Invoice', 199, 48), (903, 'Invoice', 106, 16), (903, 'Invoice', 107, 17), (903, 'Invoice', 108, 18),
 (904, 'Invoice', 101, 10), (905, 'Invoice', 101, 10), (905, 'Invoice', 102, 20),
 (910, 'Invoice', 109, 50), (910, 'Invoice', 110, 60), (911, 'Invoice', 109, 50), (911, 'Invoice', 110, 60),
 (912, 'Invoice', 109, 50), (912, 'Invoice', 111, 70), (913, 'Invoice', 110, 60), (913, 'Invoice', 111, 70),
 (920, 'Invoice', 112, 100), (920, 'Invoice', 113, 100), (920, 'Invoice', 114, 60), (920, 'Invoice', 115, 100), (920, 'Invoice', 116, 75),
 (921, 'Invoice', 117, 70), (922, 'Invoice', 118, 70), (923, 'Invoice', 119, 70), (924, 'Invoice', 112, 1),
 (930, 'Hosting', 101, 5), (930, 'Addon', 109, 5), (930, 'Hosting', 109, 1);
INSERT INTO tblaccounts (invoiceid, gateway, description, amountin, amountout) VALUES
 (101, 'stripe', 'Invoice Payment', 10, 0), (102, 'stripe', 'Invoice Payment', 20, 0),
 (112, '', 'Applied Debit Note for Late Fees', 0, 10),
 (113, 'stripe', 'Invoice Payment', 40, 0), (113, 'stripe', 'Refund of Transaction ID 1', 0, 5),
 (116, '', 'Applied Credit Note funded by Client Credit', 25, 0);

-- Query 3: paid mass payment invoices with an original still open
INSERT INTO tblinvoices (id, userid, status, date, duedate, datepaid, subtotal, tax, tax2, credit, total) VALUES
 (301, 4, 'Unpaid',          '2026-04-01', '2026-04-10', NULL, 100, 0, 0, 0, 100),   -- the credit never arrived: query 3
 (302, 4, 'Overdue',         '2026-04-01', '2026-04-10', NULL, 100, 0, 0, 0, 100),   -- WHMCS 9: credit arrived, late fee of 10 left: query 3
 (303, 4, 'Payment Pending', '2026-04-01', '2026-04-10', NULL, 110, 0, 0, 100, 10),  -- WHMCS 8: credit arrived, late fee of 10 left: query 3
 (304, 4, 'Collections',     '2026-04-01', '2026-04-10', NULL, 20, 0, 0, 0, 20),     -- query 3, mass invoice with no real paid date
 (305, 4, 'Paid',            '2026-04-01', '2026-04-10', '2026-04-12 10:00:00', 30, 0, 0, 30, 0), -- worked: healthy
 (306, 4, 'Unpaid',          '2026-04-01', '2026-04-10', NULL, 45, 0, 0, 0, 45),     -- its mass invoice was refunded: healthy
 (940, 4, 'Paid',            '2026-04-12', '2026-04-12', '2026-04-12 10:00:00', 330, 0, 0, 0, 330),
 (941, 4, 'Paid',            '2026-04-12', '2026-04-12', '1970-01-01 00:00:00', 20, 0, 0, 0, 20),
 (942, 4, 'Refunded',        '2026-04-12', '2026-04-12', '2026-04-12 10:00:00', 45, 0, 0, 0, 45),
 (943, 4, 'Paid',            '2026-04-12', '2026-04-12', '2026-04-13 10:00:00', 9, 0, 0, 0, 9); -- ordinary invoice, service ID 301: healthy
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (940, 'Invoice', 301, 100), (940, 'Invoice', 302, 100), (940, 'Invoice', 303, 100), (940, 'Invoice', 305, 30),
 (941, 'Invoice', 304, 20), (942, 'Invoice', 306, 45), (943, 'Hosting', 301, 9);
INSERT INTO tblaccounts (invoiceid, gateway, description, amountin, amountout) VALUES
 (940, 'stripe', 'Invoice Payment', 330, 0), (941, 'stripe', 'Invoice Payment', 20, 0), (942, 'stripe', 'Invoice Payment', 45, 0),
 (302, '', 'Applied Debit Note for Late Fees', 0, 10), (302, '', 'Applied Credit Note funded by Client Credit', 100, 0);

-- Query 4: originals paid twice
INSERT INTO tblinvoices (id, userid, status, date, duedate, datepaid, subtotal, tax, tax2, credit, total) VALUES
 (401, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 20, 0, 0, 20, 0),    -- card, then the leftover marked paid by hand: query 4
 (402, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 30, 3, 1, 34, 0),    -- on two paid mass invoices, taxed: query 4
 (403, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 50, 5, 2, 57, 0),    -- taxed, one mass payment: healthy
 (404, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 100, 0, 0, 60, 40),  -- 40 by card, the other 60 by mass payment: healthy
 (405, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 80, 0, 0, 80, 0),    -- paid twice, card refunded: healthy
 (406, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 70, 0, 0, 70, 0),    -- paid twice, refunded on the mass invoice: healthy
 (407, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 100, 0, 0, 0, 100),  -- WHMCS 9, late fee paid by the mass payment, notes only: healthy
 (408, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 25, 0, 0, 0, 25),    -- WHMCS 9, card and mass payment, excess moved to credit: query 4
 (409, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 12, 0, 0, 0, 12),    -- one cent over: healthy
 (410, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 90, 0, 0, 0, 90),    -- its mass invoice was cancelled: healthy
 (411, 7, 'Paid', '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 14, 0, 0, 0, 14),    -- payment with no gateway plus mass payment: query 4
 (950, 7, 'Paid', '2026-05-09', '2026-05-09', '2026-05-09 10:00:00', 442.01, 0, 0, 0, 442.01),
 (951, 7, 'Paid', '2026-05-09', '2026-05-09', '2026-05-09 11:00:00', 34, 0, 0, 0, 34),
 (952, 7, 'Paid', '2026-05-09', '2026-05-09', '2026-05-09 11:00:00', 70, 0, 0, 0, 70),
 (953, 7, 'Cancelled', '2026-05-09', '2026-05-09', NULL, 90, 0, 0, 0, 90),
 (954, 7, 'Paid', '2026-05-09', '2026-05-09', '2026-05-09 11:00:00', 90, 0, 0, 0, 90);    -- ordinary invoice, service ID 410: healthy
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (950, 'Invoice', 401, 20), (950, 'Invoice', 402, 34), (950, 'Invoice', 403, 57), (950, 'Invoice', 404, 60), (950, 'Invoice', 405, 80),
 (950, 'Invoice', 407, 110), (950, 'Invoice', 408, 25), (950, 'Invoice', 409, 0.01), (950, 'Invoice', 411, 14),
 (951, 'Invoice', 402, 34), (952, 'Invoice', 406, 70), (953, 'Invoice', 410, 90), (954, 'Hosting', 410, 90);
INSERT INTO tblaccounts (invoiceid, gateway, description, amountin, amountout) VALUES
 (401, 'stripe', 'Invoice Payment', 20, 0), (404, 'stripe', 'Invoice Payment', 40, 0),
 (405, 'stripe', 'Invoice Payment', 80, 0), (405, 'stripe', 'Refund of Transaction ID 2', 0, 80),
 (406, 'stripe', 'Invoice Payment', 70, 0), (952, 'stripe', 'Invoice Payment', 70, 0), (952, 'stripe', 'Refund of Transaction ID 3', 0, 70),
 (407, '', 'Applied Debit Note for Late Fees', 0, 10), (407, '', 'Applied Credit Note funded by Client Credit', 110, 0),
 (408, 'stripe', 'Invoice Payment', 25, 0), (408, '', 'Applied Debit Note for Invoice Overpayment Credited to Client Account', 0, 25), (408, '', 'Applied Credit Note funded by Client Credit', 25, 0),
 (409, 'stripe', 'Invoice Payment', 12, 0), (410, 'stripe', 'Invoice Payment', 90, 0), (411, '', 'Invoice Payment', 14, 0),
 (950, 'stripe', 'Invoice Payment', 442.01, 0), (950, '', 'Applied Debit Note for Late Fees', 0, 1), (951, 'stripe', 'Invoice Payment', 34, 0);

-- Query 5: credit from a mass payment that never reached the invoice
INSERT INTO tblinvoices (id, userid, status, date, duedate, subtotal, total) VALUES
 (501, 5, 'Unpaid', '2026-06-01', '2026-06-10', 50, 50), (502, 6, 'Paid', '2026-06-01', '2026-06-10', 20, 20),
 (503, 8, 'Paid', '2026-06-01', '2026-06-10', 100, 0), (504, 9, 'Paid', '2026-06-01', '2026-06-10', 40, 40),
 (505, 7, 'Paid', '2026-06-01', '2026-06-10', 33, 33), (507, 12, 'Paid', '2026-06-01', '2026-06-10', 60, 60), (508, 13, 'Paid', '2026-06-01', '2026-06-10', 5, 5);
INSERT INTO tblcredit (clientid, description, amount) VALUES
 (5, 'Mass Invoice Payment Credit for Invoice #501', 50),                                                             -- never applied: query 5
 (6, 'Mass Invoice Payment Credit for Invoice #502', 20), (6, 'Credit Applied to Invoice #502', -5),                  -- 15 left, 8 on the balance: query 5
 (8, 'Mass Invoice Payment Credit for Invoice #503', 100), (8, 'Credit Applied to Invoice #503', -100),               -- applied, balance is something else: healthy
 (9, 'Mass Invoice Payment Credit for Invoice #504', 40), (9, 'Fund Credit Note 7 for Invoice #504', -40),            -- applied by WHMCS 9: healthy
 (7, 'Mass Invoice Payment Credit for Invoice #505', 33),                                                             -- spent since, balance is 0: healthy
 (10, 'Mass Invoice Payment Credit for Invoice #506', 25), (10, 'Credit Applied to Invoice #50', -25),                -- invoice deleted: query 5
 (11, 'Invoice #501 Overpayment', 30), (11, 'Credit Removed from Invoice #501', 5),                                   -- other credit: healthy
 (12, 'Mass Invoice Payment Credit for Invoice #507 (edited)', 60), (12, 'Credit Applied to Invoice #507', -60),      -- text added by hand, applied: healthy
 (13, 'Mass Invoice Payment Credit for Invoice #508', 5);                                                             -- one cent on the balance: healthy

-- One more of each: every open status, the same original twice on one mass payment invoice, small differences and split payments.
INSERT INTO tblclients VALUES (14, 90), (15, 90), (16, 90);
INSERT INTO tblinvoices (id, userid, status, date, duedate, datepaid, subtotal, total) VALUES
 (120, 14, 'Payment Pending', '2026-02-01', '2026-02-11', NULL, 5, 5), (121, 14, 'Overdue', '2026-02-01', '2026-02-12', NULL, 6, 6),
 (122, 14, 'Collections',     '2026-02-01', '2026-02-13', NULL, 7, 7),                       -- 120 to 122, and 118, on two open mass invoices: query 2
 (123, 14, 'Unpaid',          '2026-02-01', '2026-02-14', NULL, 8, 8),                       -- twice on one mass invoice: healthy
 (124, 14, 'Unpaid',          '2026-02-01', '2026-02-01', NULL, 9.50, 9.50),                 -- 0.50 more than the line: query 6
 (307, 14, 'Unpaid',          '2026-04-01', '2026-04-10', NULL, 11, 11),                     -- its mass invoice was paid last: first in query 3
 (412, 14, 'Paid',            '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 100, 100),  -- late fee, two card payments and a mass payment: query 4
 (413, 14, 'Paid',            '2026-05-01', '2026-05-10', '2026-05-09 10:00:00', 10, 10),    -- 0.50 over: query 4
 (925, 14, 'Unpaid',          '2026-03-06', '2026-03-06', NULL, 34, 34), (926, 14, 'Collections', '2026-03-06', '2026-03-06', NULL, 18, 18),
 (944, 14, 'Paid',            '2026-04-20', '2026-04-20', '2026-04-20 10:00:00', 11, 11),
 (955, 14, 'Paid',            '2026-05-09', '2026-05-09', '2026-05-09 11:00:00', 120.50, 120.50);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (925, 'Invoice', 120, 5), (925, 'Invoice', 121, 6), (925, 'Invoice', 122, 7), (925, 'Invoice', 122, 7), (925, 'Invoice', 123, 8), (925, 'Invoice', 123, 8), (925, 'Invoice', 124, 9), (925, 'Invoice', 118, 71),
 (926, 'Invoice', 120, 5), (926, 'Invoice', 121, 6), (926, 'Invoice', 122, 7),
 (944, 'Invoice', 307, 11), (955, 'Invoice', 412, 60), (955, 'Invoice', 412, 50), (955, 'Invoice', 413, 10.50);
INSERT INTO tblaccounts (invoiceid, gateway, description, amountin, amountout) VALUES
 (412, '', 'Applied Debit Note for Late Fees', 0, 6), (412, '', 'Applied Debit Note for Late Fees', 0, 4), (412, 'stripe', 'Invoice Payment', 70, 0), (412, 'stripe', 'Invoice Payment', 40, 0);
INSERT INTO tblcredit (clientid, description, amount) VALUES
 (14, 'Mass Invoice Payment Credit for Invoice #509', 20), (14, 'Mass Invoice Payment Credit for Invoice #509', 10),
 (14, 'Credit Applied to Invoice #509', -4), (14, 'Credit Applied to Invoice #509', -6),   -- two mass payments, applied in two parts, 20 left: query 5
 (15, 'Mass Invoice Payment Credit for Invoice #510', 10), (15, 'Credit Applied to Invoice #510', -9.50);  -- 0.50 left: query 5
