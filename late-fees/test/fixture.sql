-- Synthetic data only: the few WHMCS columns these queries read. Rows with gateway '' are the credit and debit notes WHMCS 9 writes.
-- Query 5 looks back from today, so its invoices are dated from CURDATE().
CREATE TABLE tblclients (id INT PRIMARY KEY, latefeeoveride TINYINT NOT NULL);
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, duedate DATE, datepaid DATETIME NULL, credit DECIMAL(16,2), total DECIMAL(16,2), status VARCHAR(20), paymentmethod VARCHAR(30));
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), description TEXT, amount DECIMAL(16,2));
CREATE TABLE tblaccounts (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, gateway VARCHAR(30), date DATETIME, description VARCHAR(100), amountin DECIMAL(16,2), amountout DECIMAL(16,2));

INSERT INTO tblclients VALUES (1, 0), (2, 0), (3, 0), (4, 0), (5, 0), (9, 1);
INSERT INTO tblconfiguration VALUES ('AddLateFeeDays', '5'), ('InvoiceLateFeeAmount', '10%'), ('LateFeeType', 'Percentage');

INSERT INTO tblinvoices VALUES
 (101, 1, '2025-01-10', NULL,                  0, 100.00, 'Cancelled', 'stripe'),        -- fee on the due date: query 1
 (102, 1, '2025-01-20', NULL,                  0, 100.00, 'Unpaid', 'stripe'),           -- due date moved after the fee: query 1
 (103, 1, '2025-01-10', '2025-01-20 09:00:00', 0, 100.00, 'Paid', 'stripe'),             -- fee one day late, paid with it: healthy
 (104, 1, '2025-01-10', '2025-01-10 18:00:00', 0, 110.00, 'Paid', 'stripe'),             -- fee line, paid on the due date: query 1
 (105, 1, '2025-01-10', '2025-01-11 09:00:00', 0, 110.00, 'Paid', 'stripe'),             -- fee line, paid a day late: healthy
 (106, 1, '2025-01-10', '1970-01-01 00:00:00', 0, 110.00, 'Paid', 'stripe'),             -- fee line, no real paid date: healthy
 (107, 1, '2025-01-10', '2025-01-09 09:00:00', 0, 110.00, 'Cancelled', 'stripe'),        -- fee line, cancelled: healthy
 (108, 1, '2025-01-10', '2025-01-09 09:00:00', 0, 100.00, 'Paid', 'stripe'),             -- paid in time, no fee: healthy
 (201, 2, '2025-02-10', NULL,                  0, 100.00, 'Unpaid', 'stripe'),           -- paid 100, fee of 10 left: query 2
 (202, 2, '2025-02-09', NULL,                  0, 110.00, 'Overdue', 'stripe'),          -- older version, paid 104 of 110: query 2
 (203, 2, '2025-02-10', NULL,                  0, 100.00, 'Unpaid', 'stripe'),           -- nothing paid: healthy
 (204, 2, '2025-02-10', NULL,                  0, 100.00, 'Unpaid', 'stripe'),           -- paid 50, more than the fee left: healthy
 (205, 2, '2025-02-10', NULL,                  0, 100.00, 'Unpaid', 'stripe'),           -- paid with the fee, still open: healthy here
 (206, 2, '2025-02-12', NULL,                  60.00, 40.00, 'Unpaid', 'stripe'),        -- 60 of credit already off the total and 40 paid, fee left: query 2
 (207, 2, '2025-02-10', NULL,                  0, 5.00, 'Unpaid', 'stripe'),             -- nothing paid, total under the fee: healthy
 (301, 3, '2025-03-10', '2025-03-20 09:00:00', 0, 100.00, 'Paid', 'paypal'),             -- paid without the fee: query 3
 (302, 3, '2025-03-10', '2025-03-20 09:00:00', 0, 100.00, 'Paid', 'paypal'),             -- fee waived by a credit note: healthy
 (303, 3, '2025-03-10', '2025-03-20 09:00:00', 0, 100.00, 'Paid', 'paypal'),             -- paid with the fee, fee refunded: healthy
 (304, 3, '2025-03-10', '1970-01-01 00:00:00', 0, 100.00, 'Paid', 'paypal'),             -- part of the fee missing, no paid date: query 3
 (305, 3, '2025-03-10', '2025-03-20 09:00:00', 0, 100.00, 'Paid', 'paypal'),             -- no late fee, 10 short: healthy here
 (307, 3, '2025-03-10', '2025-03-20 09:00:00', 60.00, 40.00, 'Paid', 'paypal'),          -- 60 of credit already off the total and 40 paid, no fee: query 3
 (306, 3, '2025-03-10', '2025-03-20 09:00:00', 0, 100.00, 'Paid', 'paypal'),             -- one cent short: healthy
 (401, 4, '2025-04-10', '2025-04-20 09:00:00', 0, 110.00, 'Paid', 'stripe'),             -- old fee line plus a WHMCS 9 note: query 4
 (402, 4, '2025-04-10', '2025-04-20 09:00:00', 0, 115.00, 'Paid', 'stripe'),             -- two fee lines: query 4
 (403, 4, '2025-04-10', '2025-04-20 09:00:00', 0, 110.00, 'Paid', 'stripe'),             -- one fee and a fee set to 0.00: healthy
 (404, 4, '2025-04-10', '2025-04-20 09:00:00', 0, 100.00, 'Paid', 'stripe');             -- fee and an overpayment note: healthy

INSERT INTO tblinvoices VALUES
 (501, 5, CURDATE() - INTERVAL 7 DAY,   NULL, 0, 100.00, 'Unpaid', 'stripe'),            -- open, 7 days late: query 5
 (502, 5, CURDATE() - INTERVAL 6 DAY,   NULL, 0, 100.00, 'Unpaid', 'stripe'),            -- the cron may add it today: healthy
 (503, 9, CURDATE() - INTERVAL 40 DAY,  NULL, 0, 100.00, 'Unpaid', 'stripe'),            -- late fees off for this client: healthy
 (504, 5, CURDATE() - INTERVAL 60 DAY,  CURDATE() - INTERVAL 30 DAY, 0, 100.00, 'Paid', 'stripe'), -- paid 30 days late: query 5
 (505, 5, CURDATE() - INTERVAL 60 DAY,  CURDATE() - INTERVAL 58 DAY, 0, 100.00, 'Paid', 'stripe'), -- paid before the fee was due: healthy
 (506, 5, CURDATE() - INTERVAL 50 DAY,  NULL, 0, 100.00, 'Unpaid', 'stripe'),            -- has the note: healthy
 (507, 5, CURDATE() - INTERVAL 50 DAY,  NULL, 0, 110.00, 'Unpaid', 'stripe'),            -- has the fee line: healthy
 (508, 5, CURDATE() - INTERVAL 50 DAY,  NULL, 0, 50.00, 'Unpaid', 'stripe'),             -- Add Funds: healthy
 (509, 5, CURDATE() - INTERVAL 50 DAY,  NULL, 0, 50.00, 'Unpaid', 'stripe'),             -- mass payment: healthy
 (510, 5, CURDATE() - INTERVAL 50 DAY,  NULL, 0, 100.00, 'Cancelled', 'stripe'),         -- cancelled: healthy
 (511, 5, CURDATE() - INTERVAL 400 DAY, NULL, 0, 100.00, 'Unpaid', 'stripe'),            -- over 12 months ago: healthy here
 (512, 5, CURDATE() - INTERVAL 50 DAY,  NULL, 0, 0.00, 'Unpaid', 'stripe');              -- nothing to pay: healthy

INSERT INTO tblinvoiceitems (invoiceid, type, description, amount) VALUES
 (101, 'Hosting', 'Plan', 100.00), (108, 'Hosting', 'Plan', 100.00),
 (104, 'LateFee', 'Late Fee (Added 01/10/2025)', 10.00), (105, 'LateFee', 'Late Fee (Added 01/11/2025)', 10.00),
 (106, 'LateFee', 'Late Fee (Added 01/16/2025)', 10.00), (107, 'LateFee', 'Late Fee (Added 01/16/2025)', 10.00),
 (202, 'LateFee', 'Late Fee (Added 02/15/2025)', 10.00),
 (401, 'LateFee', 'Late Fee (Added 04/15/2025)', 10.00),
 (402, 'LateFee', 'Late Fee (Added 04/15/2025)', 10.00), (402, 'LateFee', 'Late Fee (Added 04/17/2025)', 5.00),
 (403, 'LateFee', 'Late Fee (Added 04/15/2025)', 10.00), (403, 'LateFee', 'Late Fee (Added 04/17/2025)', 0.00),
 (501, 'Hosting', 'Plan', 100.00),
 (507, 'LateFee', 'Late Fee', 10.00), (508, 'AddFunds', 'Add Funds', 50.00), (509, 'Invoice', 'Invoice #501', 50.00);

INSERT INTO tblaccounts (invoiceid, gateway, date, description, amountin, amountout) VALUES
 (101, '', '2025-01-10 13:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (102, '', '2025-01-15 13:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (103, '', '2025-01-11 00:05:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (103, 'stripe', '2025-01-20 09:00:00', 'Invoice Payment', 110.00, 0),
 (104, 'stripe', '2025-01-10 18:00:00', 'Invoice Payment', 110.00, 0),
 (105, 'stripe', '2025-01-11 09:00:00', 'Invoice Payment', 110.00, 0),
 (106, 'stripe', '2025-01-11 09:00:00', 'Invoice Payment', 110.00, 0),
 (201, '', '2025-02-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (201, 'stripe', '2025-02-16 09:00:00', 'Invoice Payment', 100.00, 0),
 (202, 'stripe', '2025-02-16 09:00:00', 'Invoice Payment', 104.00, 0),
 (203, '', '2025-02-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (204, '', '2025-02-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (204, 'stripe', '2025-02-16 09:00:00', 'Invoice Payment', 50.00, 0),
 (205, '', '2025-02-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (205, 'stripe', '2025-02-16 09:00:00', 'Invoice Payment', 110.00, 0),
 (206, '', '2025-02-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (206, 'stripe', '2025-02-16 09:00:00', 'Invoice Payment', 40.00, 0),
 (207, '', '2025-02-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (301, '', '2025-03-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (301, 'paypal', '2025-03-20 09:00:00', 'Invoice Payment', 100.00, 0),
 (302, '', '2025-03-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (302, 'paypal', '2025-03-20 09:00:00', 'Invoice Payment', 100.00, 0),
 (302, '', '2025-03-20 09:00:00', 'Applied Credit Note', 10.00, 0),
 (303, '', '2025-03-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (303, 'paypal', '2025-03-20 09:00:00', 'Invoice Payment', 110.00, 0),
 (303, 'paypal', '2025-03-21 09:00:00', 'Refund', 0, 10.00),
 (304, '', '2025-03-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (304, 'paypal', '2025-03-20 09:00:00', 'Invoice Payment', 107.00, 0),
 (305, 'paypal', '2025-03-20 09:00:00', 'Invoice Payment', 90.00, 0),
 (307, '', '2025-03-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00), (307, 'paypal', '2025-03-20 09:00:00', 'Invoice Payment', 40.00, 0),
 (306, '', '2025-03-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (306, 'paypal', '2025-03-20 09:00:00', 'Invoice Payment', 109.99, 0),
 (401, '', '2025-04-16 09:00:00', 'Applied Debit Note for Late Fees', 0, 11.00),
 (401, 'stripe', '2025-04-20 09:00:00', 'Invoice Payment', 121.00, 0),
 (402, 'stripe', '2025-04-20 09:00:00', 'Invoice Payment', 115.00, 0),
 (403, 'stripe', '2025-04-20 09:00:00', 'Invoice Payment', 110.00, 0),
 (404, '', '2025-04-15 09:00:00', 'Applied Debit Note for Late Fees', 0, 10.00),
 (404, 'stripe', '2025-04-20 09:00:00', 'Invoice Payment', 130.00, 0),
 (404, '', '2025-04-20 09:00:00', 'Applied Debit Note for Overpayment', 0, 20.00),
 (506, '', NOW(), 'Applied Debit Note for Late Fees', 0, 10.00);
