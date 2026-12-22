-- Synthetic data only: the few WHMCS columns these queries read. Rows with gateway '' are the credit and debit notes WHMCS 9 writes.
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, date DATE, duedate DATE, datepaid DATETIME NULL, total DECIMAL(16,2), status VARCHAR(20), paymentmethod VARCHAR(30));
CREATE TABLE tblaccounts (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, gateway VARCHAR(30), date DATETIME, description VARCHAR(100), amountin DECIMAL(16,2), amountout DECIMAL(16,2));

INSERT INTO tblinvoices VALUES
 (101, 1, '2026-01-01', '2026-01-10', '2026-01-12 09:00:00', 50.00, 'Paid', 'banktransfer'),  -- no transaction at all: query 1
 (102, 1, '2026-01-02', '2026-01-10', '1970-01-01 00:00:00', 60.00, 'Paid', 'stripe'),        -- only a 0.00 "slip issued" row, no paid date: query 1
 (103, 1, '2026-01-03', '2026-01-10', '2026-01-10 09:00:00', 50.00, 'Paid', 'stripe'),        -- paid in full: healthy
 (104, 1, '2026-01-04', '2026-01-10', '2026-01-10 09:00:00', 0.00,  'Paid', 'stripe'),        -- nothing to pay: healthy
 (105, 1, '2026-01-05', '2026-01-10', NULL,                  50.00, 'Unpaid', 'stripe'),      -- open with no money: healthy
 (201, 2, '2026-02-01', '2026-02-10', '2026-02-12 09:00:00', 100.00, 'Paid', 'banktransfer'), -- Mark Paid, no payment: query 2
 (202, 2, '2026-02-02', '2026-02-10', '1970-01-01 00:00:00', 100.00, 'Paid', 'stripe'),       -- 40 paid, 60 closed by a note: query 2
 (203, 2, '2026-02-03', '2026-02-10', '2026-02-12 09:00:00', 100.00, 'Paid', 'stripe'),       -- paid in full, note only waived the late fee: healthy
 (204, 2, '2026-02-04', '2026-02-10', '2026-02-12 09:00:00', 100.00, 'Paid', 'stripe'),       -- paid with the client's own credit: healthy
 (205, 2, '2026-02-05', '2026-02-10', '2026-02-12 09:00:00', 100.00, 'Paid', 'stripe'),       -- refunded in part, WHMCS wrote a note: healthy
 (206, 2, '2026-02-06', '2026-02-10', NULL,                  100.00, 'Cancelled', 'stripe'),  -- cancelled with its note: healthy
 (207, 2, '2026-02-07', '2026-02-10', '2026-02-12 09:00:00', 100.00, 'Paid', 'stripe'),       -- a cent short after rounding: healthy
 (301, 3, '2026-03-01', '2026-03-10', '2026-03-12 09:00:00', 80.00, 'Paid', 'stripe'),        -- 30 of 80 arrived in two payments: query 3
 (302, 3, '2026-03-02', '2026-03-10', '1970-01-01 00:00:00', 80.00, 'Paid', 'stripe'),        -- 79 of 80 arrived, late fee on top: query 3
 (303, 3, '2026-03-03', '2026-03-10', '2026-03-12 09:00:00', 80.00, 'Paid', 'stripe'),        -- 80 in, 20 refunded: healthy
 (304, 3, '2026-03-04', '2026-03-10', '2026-03-12 09:00:00', 80.00, 'Paid', 'stripe'),        -- 79.99 of 80: healthy
 (305, 3, '2026-03-05', '2026-03-10', NULL,                  80.00, 'Unpaid', 'stripe'),      -- part paid and still open: healthy
 (306, 3, '2026-03-06', '2026-03-10', '2026-03-12 09:00:00', 80.00, 'Paid', 'stripe'),        -- 50 in, 10 refunded: left out of query 3
 (401, 4, '2026-04-01', '2026-04-10', '2026-04-10 09:00:00', 70.00, 'Paid', 'stripe'),        -- everything refunded: query 4
 (402, 4, '2026-04-02', '2026-04-10', '2026-04-10 09:00:00', 70.00, 'Paid', 'stripe'),        -- charged back later, WHMCS 9 note on it: query 4, first
 (403, 4, '2026-04-03', '2026-04-10', '2026-04-10 09:00:00', 70.00, 'Paid', 'stripe'),        -- refunded, then paid again: healthy
 (404, 4, '2026-04-04', '2026-04-10', '2026-04-10 09:00:00', 70.00, 'Refunded', 'stripe'),    -- status already right: healthy
 (405, 4, '2026-04-05', '2026-04-10', '2026-04-10 09:00:00', 0.00,  'Paid', 'stripe'),        -- refunded and brought to 0.00: healthy
 (406, 4, '2026-04-06', '2026-04-10', '2026-04-10 09:00:00', 70.00, 'Paid', 'stripe'),        -- refunded except one cent of rounding: query 4
 (501, 5, '2026-05-01', '2026-05-10', '2026-05-10 09:00:00', 90.00, 'Cancelled', 'stripe'),   -- cancelled, payment kept: query 5
 (502, 5, '2026-05-02', '2026-05-10', '2026-05-12 09:00:00', 90.00, 'Cancelled', 'stripe'),   -- cancelled, 30 of 90 given back: query 5, first
 (503, 5, '2026-05-03', '2026-05-10', '2026-05-10 09:00:00', 90.00, 'Cancelled', 'stripe'),   -- cancelled and refunded: healthy
 (601, 6, '2026-06-01', '2026-06-20', NULL, 40.00, 'Unpaid', 'stripe'),                       -- paid in full, still open: query 6
 (602, 6, '2026-06-02', '2026-06-10', NULL, 40.00, 'Collections', 'stripe'),                  -- a cent short of the total: query 6, first
 (603, 6, '2026-06-03', '2026-06-20', NULL, 40.00, 'Payment Pending', 'stripe'),              -- overpaid, excess moved to credit: query 6
 (604, 6, '2026-06-04', '2026-06-20', NULL, 40.00, 'Unpaid', 'stripe'),                       -- total paid, late fee note still owed: healthy
 (605, 6, '2026-06-05', '2026-06-20', NULL, 40.00, 'Unpaid', 'stripe'),                       -- part paid: healthy
 (606, 6, '2026-06-06', '2026-06-20', NULL, 0.00,  'Unpaid', 'stripe'),                       -- nothing to pay: healthy
 (607, 6, '2026-06-07', '2026-06-20', NULL, 40.00, 'Unpaid', 'stripe'),                       -- only a credit note, no money: healthy
 (608, 6, '2026-06-08', '2026-06-20', NULL, 40.00, 'Unpaid', 'stripe'),                       -- paid, then refunded: healthy
 (609, 6, '2026-06-09', '2026-06-25', NULL, 40.00, 'Overdue', 'stripe');                      -- paid in full, still open: query 6

INSERT INTO tblaccounts (invoiceid, gateway, date, description, amountin, amountout) VALUES
 (102, 'stripe', '2026-01-02 08:00:00', 'Payment slip issued', 0.00, 0.00),
 (103, 'stripe', '2026-01-10 09:00:00', 'Invoice Payment', 50.00, 0.00),
 (201, '',       '2026-02-12 09:00:00', 'Applied Credit Note', 100.00, 0.00),
 (202, 'stripe', '2026-02-11 09:00:00', 'Invoice Payment', 40.00, 0.00),
 (202, '',       '2026-02-12 09:00:00', 'Applied Credit Note', 60.00, 0.00),
 (203, '',       '2026-02-11 09:00:00', 'Applied Debit Note for Late Fees', 0.00, 2.00),
 (203, 'stripe', '2026-02-12 09:00:00', 'Invoice Payment', 100.00, 0.00),
 (203, '',       '2026-02-12 09:00:00', 'Applied Credit Note', 2.00, 0.00),
 (204, '',       '2026-02-12 09:00:00', 'Applied Credit Note funded by Client Credit', 100.00, 0.00),
 (205, 'stripe', '2026-02-12 09:00:00', 'Invoice Payment', 60.00, 0.00),
 (205, 'stripe', '2026-02-13 09:00:00', 'Refund of Transaction ID ch_205', 0.00, 40.00),
 (205, '',       '2026-02-13 09:00:00', 'Applied Credit Note', 40.00, 0.00),
 (206, '',       '2026-02-12 09:00:00', 'Applied Credit Note', 100.00, 0.00),
 (207, 'stripe', '2026-02-12 09:00:00', 'Invoice Payment', 99.99, 0.00),
 (207, '',       '2026-02-12 09:00:00', 'Applied Credit Note', 0.01, 0.00),
 (301, 'stripe', '2026-03-11 09:00:00', 'Invoice Payment', 10.00, 0.00),
 (301, 'stripe', '2026-03-12 09:00:00', 'Invoice Payment', 20.00, 0.00),
 (302, '',       '2026-03-11 09:00:00', 'Applied Debit Note for Late Fees', 0.00, 1.60),
 (302, 'stripe', '2026-03-12 09:00:00', 'Invoice Payment', 79.00, 0.00),
 (303, 'stripe', '2026-03-12 09:00:00', 'Invoice Payment', 80.00, 0.00),
 (303, 'stripe', '2026-03-13 09:00:00', 'Refund of Transaction ID ch_303', 0.00, 20.00),
 (304, 'stripe', '2026-03-12 09:00:00', 'Invoice Payment', 79.99, 0.00),
 (305, 'stripe', '2026-03-12 09:00:00', 'Invoice Payment', 30.00, 0.00),
 (306, 'stripe', '2026-03-12 09:00:00', 'Invoice Payment', 50.00, 0.00),
 (306, 'stripe', '2026-03-13 09:00:00', 'Refund of Transaction ID ch_306', 0.00, 10.00),
 (401, 'stripe', '2026-04-10 09:00:00', 'Invoice Payment', 70.00, 0.00),
 (401, 'stripe', '2026-04-15 09:00:00', 'Refund of Transaction ID ch_401', 0.00, 70.00),
 (401, 'stripe', '2026-06-01 09:00:00', 'Payment slip issued', 0.00, 0.00),
 (402, 'stripe', '2026-04-10 09:00:00', 'Invoice Payment', 70.00, 0.00),
 (402, 'stripe', '2026-05-20 09:00:00', 'Reversed Transaction ID ch_402', 0.00, 70.00),
 (402, '',       '2026-05-20 09:00:00', 'Applied Credit Note', 70.00, 0.00),
 (403, 'stripe', '2026-04-10 09:00:00', 'Invoice Payment', 70.00, 0.00),
 (403, 'stripe', '2026-04-11 09:00:00', 'Refund of Transaction ID ch_403', 0.00, 70.00),
 (403, 'stripe', '2026-04-12 09:00:00', 'Invoice Payment', 70.00, 0.00),
 (404, 'stripe', '2026-04-10 09:00:00', 'Invoice Payment', 70.00, 0.00),
 (404, 'stripe', '2026-04-15 09:00:00', 'Refund of Transaction ID ch_404', 0.00, 70.00),
 (405, 'stripe', '2026-04-10 09:00:00', 'Invoice Payment', 70.00, 0.00),
 (405, 'stripe', '2026-04-15 09:00:00', 'Refund of Transaction ID ch_405', 0.00, 70.00),
 (406, 'stripe', '2026-04-10 09:00:00', 'Invoice Payment', 70.00, 0.00),
 (406, 'stripe', '2026-04-12 09:00:00', 'Refund of Transaction ID ch_406', 0.00, 69.99),
 (501, 'stripe', '2026-05-10 09:00:00', 'Invoice Payment', 90.00, 0.00),
 (501, '',       '2026-05-30 09:00:00', 'Applied Credit Note', 90.00, 0.00),
 (502, 'stripe', '2026-05-12 09:00:00', 'Invoice Payment', 90.00, 0.00),
 (502, 'stripe', '2026-05-14 09:00:00', 'Refund of Transaction ID ch_502', 0.00, 30.00),
 (503, 'stripe', '2026-05-10 09:00:00', 'Invoice Payment', 90.00, 0.00),
 (503, 'stripe', '2026-05-15 09:00:00', 'Refund of Transaction ID ch_503', 0.00, 90.00),
 (601, 'stripe', '2026-06-15 09:00:00', 'Invoice Payment', 40.00, 0.00),
 (602, 'stripe', '2026-06-09 09:00:00', 'Invoice Payment', 39.99, 0.00),
 (603, 'stripe', '2026-06-15 09:00:00', 'Invoice Payment', 45.00, 0.00),
 (603, '',       '2026-06-15 09:00:00', 'Applied Debit Note for Invoice Overpayment Credited to Client', 0.00, 5.00),
 (604, '',       '2026-06-21 09:00:00', 'Applied Debit Note for Late Fees', 0.00, 4.00),
 (604, 'stripe', '2026-06-22 09:00:00', 'Invoice Payment', 40.00, 0.00),
 (605, 'stripe', '2026-06-15 09:00:00', 'Invoice Payment', 10.00, 0.00),
 (606, 'stripe', '2026-06-15 09:00:00', 'Invoice Payment', 5.00, 0.00),
 (607, '',       '2026-06-15 09:00:00', 'Applied Credit Note', 40.00, 0.00),
 (608, 'stripe', '2026-06-15 09:00:00', 'Invoice Payment', 40.00, 0.00),
 (608, 'stripe', '2026-06-16 09:00:00', 'Refund of Transaction ID ch_608', 0.00, 40.00),
 (609, 'stripe', '2026-06-15 09:00:00', 'Invoice Payment', 40.00, 0.00),
 (999, 'stripe', '2026-06-15 09:00:00', 'Invoice Payment', 15.00, 0.00);
