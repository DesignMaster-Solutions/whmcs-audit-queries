-- Synthetic data. Only the columns the queries read. Dates count back from today. Each row has one job, named in the comment.
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, date DATE, duedate DATE, total DECIMAL(16,2), status VARCHAR(20), paymentmethod VARCHAR(30), updated_at TIMESTAMP NULL);
CREATE TABLE tblaccounts (id INT PRIMARY KEY AUTO_INCREMENT, userid INT, gateway VARCHAR(30), date DATETIME, description VARCHAR(80), amountin DECIMAL(16,2), amountout DECIMAL(16,2), transid VARCHAR(40), invoiceid INT);
CREATE TABLE tblgatewaylog (id INT PRIMARY KEY, date DATETIME, gateway TEXT, data TEXT, result TEXT);
CREATE TABLE tbltransaction_history (id INT PRIMARY KEY, invoice_id INT, gateway VARCHAR(32), transaction_id VARCHAR(255), completed TINYINT, amount DECIMAL(16,2), created_at TIMESTAMP NULL);

-- Query 1
INSERT INTO tblgatewaylog VALUES
 (1, CURDATE() - INTERVAL 80 DAY, 'PayPal Payments', 'error => First reason\n', 'Signature Verification Failed'),
 (2, CURDATE() - INTERVAL 5 DAY, 'PayPal Payments', 'nothing useful', 'Signature Verification Failed'),
 (3, CURDATE() - INTERVAL 2 DAY, 'PayPal Payments', 'payload => \nerror => Newest reason\nevent => x\n', 'Signature Verification Failed'),
 (4, CURDATE() - INTERVAL 90 DAY, 'Acme', 'x_hash => abc\n', 'Hash Verification Failure'),              -- last day of the window
 (5, CURDATE() - INTERVAL 91 DAY, 'Acme', 'x_hash => abc\n', 'Hash Verification Failure'),              -- no: too old
 (6, CURDATE() - INTERVAL 3 DAY, 'Stripe Webhooks', 'error => Gateway Module "stripe" Not Activated\n', 'Invalid Response'),
 (7, CURDATE() - INTERVAL 3 DAY, 'Acme', '', 'Invoice ID Not Found'),
 (8, CURDATE() - INTERVAL 4 DAY, 'PayPal Basic', '', 'Unrecognised Currency'),
 (9, CURDATE() - INTERVAL 3 DAY, 'Acme', '', 'Module Not Activated'),
 (10, CURDATE() - INTERVAL 1 DAY, 'Acme', 'error => card declined\n', 'Declined');                      -- no: the client's card, not the notification

-- Query 2
INSERT INTO tblinvoices VALUES
 (101, 1, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 6 DAY, 50, 'Unpaid', 'acme', NULL),
 (102, 1, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 5 DAY, 50, 'Payment Pending', 'acme', CURDATE()),
 (103, 2, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 4 DAY, 50, 'Collections', 'acme', NULL),
 (104, 2, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 4 DAY, 50, 'Unpaid', 'acme', NULL),         -- credit and a refund line are not a payment
 (105, 3, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 3 DAY, 50, 'Unpaid', 'acme', NULL),         -- no: the log names 1050 and 105.00
 (106, 3, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 3 DAY, 50, 'Unpaid', 'acme', NULL),         -- no: 106 is an amount
 (107, 3, CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 3 DAY, 50, 'Unpaid', 'acme', NULL),          -- no: logged before the invoice existed
 (108, 3, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 3 DAY, 50, 'Paid', 'acme', NULL),           -- no: paid
 (109, 3, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 3 DAY, 0, 'Unpaid', 'acme', NULL),          -- no: nothing to pay
 (110, 3, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 3 DAY, 50, 'Unpaid', 'acme', NULL);         -- no: declined
INSERT INTO tblgatewaylog VALUES
 (20, CURDATE() - INTERVAL 7 DAY, 'Acme', 'Invoice ID => 101\nAmount => 50.00\n', 'Success'),
 (21, CURDATE() - INTERVAL 6 DAY, 'Acme', 'Invoice ID => 101\nAmount => 50.00\n', 'Success'),           -- same invoice again: one line, newest entry
 (22, CURDATE() - INTERVAL 6 DAY, 'Other', 'order_id => 101\n', 'Approved'),
 (23, CURDATE() - INTERVAL 6 DAY, 'PayPal Basic', 'txn_id => 9X\ncustom => 102', 'Completed'),
 (24, CURDATE() - INTERVAL 20 DAY, 'Acme', 'client_reference => 103\n', 'Paid'),                        -- the day the invoice was created
 (25, CURDATE() - INTERVAL 6 DAY, 'Acme', 'invoiceid => 104\n', 'Successful'),
 (26, CURDATE() - INTERVAL 6 DAY, 'Acme', 'invoiceid => 1050\ninvoice_total => 105.00\n', 'Success'),
 (27, CURDATE() - INTERVAL 6 DAY, 'Acme', 'invoice\namount => 106\n', 'Success'),
 (28, CURDATE() - INTERVAL 6 DAY, 'Acme', 'invoiceid => 107\n', 'Success'),
 (29, CURDATE() - INTERVAL 6 DAY, 'Acme', 'invoiceid => 108\n', 'Success'),
 (30, CURDATE() - INTERVAL 6 DAY, 'Acme', 'invoiceid => 109\n', 'Success'),
 (31, CURDATE() - INTERVAL 6 DAY, 'Acme', 'invoiceid => 110\n', 'Declined'),
 (32, CURDATE() - INTERVAL 6 DAY, 'Acme', 'invoiceid => 301\n', 'Success');                             -- no: a payment is booked on 301
INSERT INTO tblaccounts (userid, gateway, date, description, amountin, amountout, transid, invoiceid) VALUES
 (2, '', CURDATE() - INTERVAL 5 DAY, 'Applied Credit Note', 10, 0, '', 104),
 (2, 'credit', CURDATE() - INTERVAL 5 DAY, 'Credit', 10, 0, '', 104),
 (2, 'acme', CURDATE() - INTERVAL 5 DAY, 'Refund', 0, 5, 'R1', 104);

-- Query 3
INSERT INTO tbltransaction_history VALUES
 (1, 101, 'stripe', 'txn_lost', 1, 50, CURDATE() - INTERVAL 7 DAY),
 (2, 999, 'stripe', 'txn_noinvoice', 1, 20, CURDATE() - INTERVAL 9 DAY),                                -- its invoice was deleted
 (3, 108, 'stripe', 'txn_booked', 1, 50, CURDATE() - INTERVAL 7 DAY),                                   -- no: booked
 (4, 101, 'stripe', 'txn_declined', 0, 50, CURDATE() - INTERVAL 7 DAY),                                 -- no: not completed
 (5, 101, 'stripe', '', 1, 50, CURDATE() - INTERVAL 7 DAY),                                             -- no: no ID to compare
 (6, 108, 'stripe', 'txn_lost2', 1, 50, CURDATE() - INTERVAL 7 DAY);
INSERT INTO tblaccounts (userid, gateway, date, description, amountin, amountout, transid, invoiceid) VALUES
 (3, 'stripe', CURDATE() - INTERVAL 7 DAY, 'Payment', 50, 0, 'txn_booked', 108);

-- Query 4
INSERT INTO tblinvoices VALUES
 (201, 4, CURDATE() - INTERVAL 60 DAY, CURDATE() - INTERVAL 40 DAY, 80, 'Payment Pending', 'sepa', CURDATE() - INTERVAL 11 DAY),
 (202, 4, CURDATE() - INTERVAL 60 DAY, CURDATE() - INTERVAL 40 DAY, 80, 'Payment Pending', 'sepa', CURDATE() - INTERVAL 30 DAY),
 (203, 4, CURDATE() - INTERVAL 60 DAY, CURDATE() - INTERVAL 40 DAY, 80, 'Payment Pending', 'sepa', CURDATE() - INTERVAL 10 DAY), -- no: still inside the 10 days
 (204, 4, CURDATE() - INTERVAL 60 DAY, CURDATE() - INTERVAL 40 DAY, 80, 'Unpaid', 'sepa', CURDATE() - INTERVAL 30 DAY);          -- no: not pending

-- Query 6, plus the same-amount trap of query 7
INSERT INTO tblinvoices VALUES
 (301, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Unpaid', 'acme', NULL),          -- 3.00 short: a fee
 (302, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Payment Pending', 'acme', CURDATE()), -- paid 100, 40 refunded
 (303, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Collections', 'acme', NULL),     -- paid 100, then a 5.00 late fee
 (304, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Unpaid', 'acme', NULL),          -- no: one cent short
 (310, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Unpaid', 'acme', NULL),          -- two cents short
 (305, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Unpaid', 'acme', NULL),          -- no: overpaid, the note is the excess
 (306, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Unpaid', 'acme', NULL),          -- no: only credit
 (307, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Unpaid', 'acme', NULL),          -- no: refunded in full
 (308, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 100, 'Paid', 'acme', NULL),            -- no: closed
 (309, 5, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 35 DAY, 0, 'Unpaid', 'acme', NULL);            -- no: total 0
INSERT INTO tblaccounts (userid, gateway, date, description, amountin, amountout, transid, invoiceid) VALUES
 (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 60, 0, 'P1a', 301), (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 37, 0, 'P1b', 301),
 (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 100, 0, 'P2', 302), (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Refund', 0, 40, 'P2r', 302),
 (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 100, 0, 'P3', 303), (5, '', CURDATE() - INTERVAL 5 DAY, 'Applied Debit Note', 0, 2, '', 303), (5, '', CURDATE() - INTERVAL 5 DAY, 'Applied Debit Note', 0, 3, '', 303),
 (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 99.99, 0, 'P4', 304), (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 99.98, 0, 'P10', 310),
 (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 105, 0, 'P5', 305), (5, '', CURDATE() - INTERVAL 5 DAY, 'Overpayment', 0, 10, '', 305),
 (5, '', CURDATE() - INTERVAL 5 DAY, 'Applied Credit Note', 30, 0, '', 306), (5, 'credit', CURDATE() - INTERVAL 5 DAY, 'Credit', 30, 0, '', 306),
 (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 100, 0, 'P7', 307), (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Refund', 0, 100, 'P7r', 307),
 (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 50, 0, 'P8', 308),
 (5, 'acme', CURDATE() - INTERVAL 5 DAY, 'Payment', 1, 0, 'P9', 309), (5, '', CURDATE() - INTERVAL 5 DAY, 'Applied Debit Note', 0, 5, '', 309);

-- Query 5: acme above still receives, so it is never quiet
INSERT INTO tblinvoices VALUES
 (401, 6, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 1 DAY, 10, 'Unpaid', 'oldpay', NULL),
 (402, 6, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 30 DAY, 10, 'Unpaid', 'oldpay', NULL),
 (403, 6, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 31 DAY, 10, 'Unpaid', 'oldpay', NULL),      -- not counted: older
 (404, 6, CURDATE() - INTERVAL 5 DAY, CURDATE(), 10, 'Unpaid', 'oldpay', NULL),                         -- not counted: due today
 (405, 6, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 2 DAY, 10, 'Paid', 'oldpay', NULL),         -- not counted: paid
 (406, 6, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 2 DAY, 0, 'Unpaid', 'oldpay', NULL),        -- not counted: total 0
 (407, 6, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 2 DAY, 10, 'Unpaid', 'fewpay', NULL),       -- no: only 4 payments before
 (408, 6, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 2 DAY, 10, 'Unpaid', 'edgepay', NULL),      -- no: last payment 30 days ago
 (411, 6, CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 2 DAY, 10, 'Unpaid', 'secondpay', NULL);
INSERT INTO tblaccounts (userid, gateway, date, description, amountin, amountout, transid, invoiceid)
SELECT 7, g.gateway, CURDATE() - INTERVAL d.d DAY, 'Payment', IF(g.gateway = 'fewpay' AND d.d = 60, 0, 10), 0, CONCAT(g.gateway, d.d), 5000 + d.d
FROM (SELECT 'oldpay' AS gateway UNION ALL SELECT 'fewpay' UNION ALL SELECT 'edgepay' UNION ALL SELECT 'secondpay') g
JOIN (SELECT 31 AS d UNION ALL SELECT 45 UNION ALL SELECT 60 UNION ALL SELECT 90 UNION ALL SELECT 120 UNION ALL SELECT 121 UNION ALL SELECT 30) d
WHERE d.d <> 30 OR g.gateway = 'edgepay';

-- Query 7
INSERT INTO tblinvoices VALUES
 (501, 8, CURDATE() - INTERVAL 9 DAY, CURDATE() - INTERVAL 40 DAY, 75, 'Unpaid', 'acme', NULL),
 (502, 8, CURDATE() - INTERVAL 9 DAY, CURDATE() - INTERVAL 40 DAY, 60, 'Collections', 'acme', NULL),
 (503, 8, CURDATE() - INTERVAL 9 DAY, CURDATE() - INTERVAL 40 DAY, 61, 'Payment Pending', 'acme', CURDATE()),
 (504, 9, CURDATE() - INTERVAL 9 DAY, CURDATE() - INTERVAL 40 DAY, 75.01, 'Unpaid', 'acme', NULL),      -- no: a cent apart
 (505, 9, CURDATE() - INTERVAL 9 DAY, CURDATE() - INTERVAL 40 DAY, 33, 'Paid', 'acme', NULL),           -- no: already paid
 (506, 9, CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 40 DAY, 44, 'Unpaid', 'acme', NULL),         -- no: paid before it existed
 (507, 9, CURDATE() - INTERVAL 9 DAY, CURDATE() - INTERVAL 40 DAY, 88, 'Unpaid', 'acme', NULL),         -- no: credit, not a payment
 (508, 9, CURDATE() - INTERVAL 9 DAY, CURDATE() - INTERVAL 40 DAY, 0, 'Unpaid', 'acme', NULL);          -- no: nothing came in
INSERT INTO tblaccounts (id, userid, gateway, date, description, amountin, amountout, transid, invoiceid) VALUES
 (901, 8, 'bank', CURDATE() - INTERVAL 9 DAY, 'Transfer', 75, 0, 'B1', 0),                              -- the day the invoice was created
 (902, 8, 'bank', CURDATE() - INTERVAL 4 DAY, 'Transfer', 60, 0, 'B2', 0),
 (903, 8, 'bank', CURDATE() - INTERVAL 4 DAY, 'Transfer', 61, 0, 'B3', 0),
 (904, 9, 'bank', CURDATE() - INTERVAL 4 DAY, 'Transfer', 75, 0, 'B4', 0),
 (905, 9, 'bank', CURDATE() - INTERVAL 4 DAY, 'Transfer', 33, 0, 'B5', 0),
 (906, 9, 'bank', CURDATE() - INTERVAL 4 DAY, 'Transfer', 44, 0, 'B6', 0),
 (907, 9, 'credit', CURDATE() - INTERVAL 4 DAY, 'Credit', 88, 0, '', 0), (908, 9, '', CURDATE() - INTERVAL 4 DAY, 'Note', 88, 0, '', 0),
 (909, 9, 'bank', CURDATE() - INTERVAL 4 DAY, 'Fee paid by us', 0, 7, 'B9', 0),
 (910, 8, 'bank', CURDATE() - INTERVAL 4 DAY, 'Transfer', 75, 0, 'B10', 5555);                          -- no: linked to another invoice
