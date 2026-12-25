-- Synthetic data. @c is the closing day (last day of last month), @m the first day of this month.
SET SESSION sql_mode = '';
SET @m = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE);
SET @c = @m - INTERVAL 1 DAY;
SET @y = @c + INTERVAL 1 YEAR;
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
INSERT INTO tblconfiguration VALUES ('DateFormat', 'DD/MM/YYYY'), ('TaxType', 'Inclusive'), ('CompanyName', 'MM Hosting');
CREATE TABLE tblcurrencies (id INT, code TEXT);
INSERT INTO tblcurrencies VALUES (1, 'USD'), (2, 'EUR');
CREATE TABLE tblclients (id INT, currency INT, status VARCHAR(10), credit DECIMAL(16,2));
INSERT INTO tblclients VALUES
 (1, 1, 'Active', 10), -- 3: 20.00 on the closing day
 (2, 1, 'Active', 0),  -- 3: all of it spent since
 (3, 2, 'Active', 5),  -- 3: credit with no log
 (4, 2, 'Active', 8),  -- all of it added since
 (5, 1, 'Closed', 3),  -- 3
 (6, 1, 'Active', 0);
CREATE TABLE tblinvoices (id INT, userid INT, date DATE, duedate DATE NULL, datepaid DATETIME NOT NULL, date_refunded TIMESTAMP NOT NULL DEFAULT '0000-00-00 00:00:00',
  date_cancelled TIMESTAMP NOT NULL DEFAULT '0000-00-00 00:00:00', total DECIMAL(16,2), taxrate DECIMAL(10,3) DEFAULT 0, taxrate2 DECIMAL(10,3) DEFAULT 0, status VARCHAR(20));
INSERT INTO tblinvoices (id, userid, date, duedate, datepaid, date_refunded, date_cancelled, total, status) VALUES
 -- open on the closing day
 (1, 1, @c - INTERVAL 20 DAY, @c - INTERVAL 10 DAY, 0, 0, 0, 100, 'Unpaid'),
 (2, 1, @c - INTERVAL 9 DAY, @c + INTERVAL 5 DAY, @c + INTERVAL 5 DAY, 0, 0, 50, 'Paid'),
 (3, 1, @m - INTERVAL 2 MONTH, @c - INTERVAL 31 DAY, @c + INTERVAL 3 DAY, 0, 0, 80, 'Paid'),                      -- 30 paid before, 50 after
 (4, 2, @c, @c, 0, 0, 0, 10, 'Unpaid'),
 (5, 2, @c - INTERVAL 21 DAY, @c - INTERVAL 1 DAY, 0, 0, @c + INTERVAL 2 DAY, 40, 'Cancelled'),                   -- WHMCS 9: late fee of 5, credit note of 45
 (6, 2, @m - INTERVAL 2 MONTH, @c - INTERVAL 30 DAY, 0, 0, 0, 6, 'Unpaid'),
 (7, 2, @m - INTERVAL 3 MONTH, @c - INTERVAL 60 DAY, 0, 0, 0, 7, 'Payment Pending'),
 (8, 2, @m - INTERVAL 3 MONTH, @c - INTERVAL 61 DAY, 0, 0, 0, 8, 'Collections'),
 (9, 2, @m - INTERVAL 4 MONTH, @c - INTERVAL 90 DAY, 0, 0, 0, 9, 'Unpaid'),
 (10, 2, @m - INTERVAL 4 MONTH, @c - INTERVAL 91 DAY, 0, 0, 0, 11, 'Unpaid'),
 (12, 1, @c - INTERVAL 12 DAY, @c + INTERVAL 2 DAY, @c + INTERVAL 1 DAY, 0, 0, 0, 'Paid'),                        -- WHMCS 8: 25 of credit used after the closing day
 (13, 1, @c - INTERVAL 14 DAY, @c - INTERVAL 2 DAY, 0, 0, 0, 40, 'Unpaid'),                                       -- WHMCS 8: was 60, 20 of credit used before
 (14, 1, @c - INTERVAL 16 DAY, @c - INTERVAL 5 DAY, 0, 0, 0, 30, 'Unpaid'),                                       -- 15 of credit used before, removed after
 (22, 1, @c - INTERVAL 8 DAY, @c - INTERVAL 1 DAY, @c + INTERVAL 1 DAY, @c + INTERVAL 4 DAY, 0, 35, 'Refunded'),
 (23, 3, @m - INTERVAL 2 MONTH, NULL, 0, 0, 0, 70, 'Unpaid'),
 (24, 3, @c - INTERVAL 7 DAY, '0000-00-00', 0, 0, 0, 71, 'Unpaid'),
 (25, 2, @c - INTERVAL 11 DAY, @c - INTERVAL 6 DAY, 0, 0, 0, 10, 'Unpaid'),                                       -- paid 12 and still open
 (30, 2, @m - INTERVAL 4 MONTH, @m - INTERVAL 4 MONTH + INTERVAL 10 DAY, 0, 0, 0, 90, 'Unpaid'),                  -- paid, then charged back
 (33, 2, @c - INTERVAL 13 DAY, @c - INTERVAL 3 DAY, 0, 0, 0, 18, 'Unpaid'),
 (38, 2, @m - INTERVAL 14 MONTH, @m - INTERVAL 14 MONTH + INTERVAL 10 DAY, 0, 0, 0, 1000, 'Unpaid'),
 -- closed by the closing day
 (11, 1, @c - INTERVAL 15 DAY, @c, @c + INTERVAL 86399 SECOND, 0, 0, 17, 'Paid'),
 (19, 1, @c - INTERVAL 18 DAY, @c, 0, 0, @c + INTERVAL 86399 SECOND, 22, 'Cancelled'),
 (20, 1, @c - INTERVAL 18 DAY, @c, 0, 0, 0, 23, 'Cancelled'),                                                     -- 5
 (21, 1, @m - INTERVAL 12 MONTH, @m - INTERVAL 12 MONTH, 0, 0, 0, 24, 'Paid'),                                    -- 5: first day of the 12 months
 (37, 1, @m - INTERVAL 12 MONTH - INTERVAL 1 DAY, @m - INTERVAL 12 MONTH, 0, 0, 0, 26, 'Paid'),                   -- too old for 5
 (26, 1, @m - INTERVAL 6 MONTH, @m - INTERVAL 6 MONTH, @m - INTERVAL 6 MONTH + INTERVAL 3 DAY, 0, 0, 100, 'Paid'), -- paid 120, WHMCS 9 books the 20 as a debit note
 (27, 1, @m - INTERVAL 6 MONTH, @m - INTERVAL 6 MONTH, @m - INTERVAL 6 MONTH + INTERVAL 3 DAY, 0, 0, 100, 'Paid'), -- paid 110, WHMCS 8 books nothing
 (28, 1, @m - INTERVAL 4 MONTH, @m - INTERVAL 4 MONTH, 0, 0, @m - INTERVAL 3 MONTH + INTERVAL 5 DAY, 33, 'Cancelled'),
 (29, 1, @m - INTERVAL 4 MONTH, @m - INTERVAL 4 MONTH, @m - INTERVAL 4 MONTH + INTERVAL 9 DAY, 0, 0, 44, 'Paid'),  -- marked Paid with no payment
 (31, 1, @m - INTERVAL 5 MONTH, @m - INTERVAL 5 MONTH, @m - INTERVAL 5 MONTH + INTERVAL 1 DAY, @m - INTERVAL 2 MONTH, 0, 15, 'Refunded'), -- 5: transaction dated a month before
 (32, 1, @m - INTERVAL 7 MONTH, @m - INTERVAL 7 MONTH, @m - INTERVAL 7 MONTH, 0, 0, 21, 'Paid'),                   -- WHMCS 9: paid with client credit
 (34, 1, @m - INTERVAL 8 MONTH, @m - INTERVAL 8 MONTH, @m - INTERVAL 8 MONTH + INTERVAL 1 DAY, 0, 0, 14, 'Paid'),  -- 5: transaction dated a month before
 (35, 2, @c - INTERVAL 19 DAY, @c, @c + INTERVAL 12 HOUR, 0, 0, 19, 'Paid'),                                      -- 5: transaction dated the next day, another month
 (36, 2, @c - INTERVAL 17 DAY, @c, @c - INTERVAL 4 DAY, 0, 0, 27, 'Paid'),                                        -- two days apart, same month
 (39, 1, @m - INTERVAL 7 MONTH, @m - INTERVAL 7 MONTH, @m - INTERVAL 7 MONTH, 0, 0, 0, 'Paid'),                    -- WHMCS 8: 11 of credit, logged a month before
 (40, 1, @m - INTERVAL 8 MONTH + INTERVAL 10 DAY, @m - INTERVAL 8 MONTH, @m - INTERVAL 9 MONTH, 0, 0, 13, 'Paid'), -- paid before it was issued
 (41, 1, @m - INTERVAL 10 MONTH, @m - INTERVAL 10 MONTH, 0, 0, @m - INTERVAL 9 MONTH + INTERVAL 5 DAY, 70, 'Cancelled'), -- WHMCS 9: late fee of 7, credit note of 77
 (43, 1, @m - INTERVAL 3 MONTH, @m - INTERVAL 3 MONTH, @m - INTERVAL 3 MONTH, 0, 0, 0, 'Paid'),                    -- WHMCS 8: 16 of credit, logged a month after
 -- never a receivable
 (15, 1, @m, @m, 0, 0, 0, 500, 'Unpaid'),
 (16, 1, @c - INTERVAL 5 DAY, @c, 0, 0, 0, 500, 'Draft'),
 (17, 1, @c - INTERVAL 5 DAY, @c, 0, 0, 0, 500, 'Unpaid'),
 (18, 1, @c - INTERVAL 5 DAY, @c, 0, 0, 0, 500, 'Unpaid'),
 -- paid in advance, 4. Totals are 0 and dates old so queries 1, 2 and 5 do not see them.
 (60, 1, '2020-01-01', '2020-01-01', @c + INTERVAL 86399 SECOND, 0, 0, 0, 'Paid'),
 (61, 1, '2020-01-01', '2020-01-01', '2020-01-01', 0, 0, 0, 'Paid'),
 (62, 1, '2020-01-01', '2020-01-01', '2020-01-01', 0, 0, 0, 'Paid'),
 (63, 1, '2020-01-01', '2020-01-01', '2020-01-01', 0, 0, 0, 'Paid'),
 (64, 1, '2020-01-01', '2020-01-01', '2020-01-01', 0, 0, 0, 'Paid'),
 (66, 2, '2020-01-01', '2020-01-01', '2020-01-01', 0, 0, 0, 'Paid'),
 (67, 2, '2020-01-01', '2020-01-01', 0, 0, 0, 0, 'Unpaid'),
 (68, 2, '2020-01-01', '2020-01-01', @m, 0, 0, 0, 'Paid'),
 (69, 2, '2020-01-01', '2020-01-01', '2020-01-01', @c + INTERVAL 86399 SECOND, 0, 0, 'Refunded'),
 (70, 2, '2020-01-01', '2020-01-01', '2020-01-01', @m, 0, 0, 'Refunded'),                                         -- refunded after the closing day
 (71, 3, '2020-01-01', '2020-01-01', '2020-01-01', 0, 0, 0, 'Paid'),
 (72, 1, '2020-01-01', '2020-01-01', '2020-01-01', 0, 0, 0, 'Paid');
INSERT INTO tblinvoices (id, userid, date, duedate, datepaid, total, taxrate, taxrate2, status) VALUES
 (65, 1, '2020-01-01', '2020-01-01', '2020-01-01', 0, 11, 10, 'Paid');
CREATE TABLE tblaccounts (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, gateway TEXT, date DATETIME, description TEXT, amountin DECIMAL(16,2), amountout DECIMAL(16,2));
INSERT INTO tblaccounts (invoiceid, gateway, date, description, amountin, amountout) VALUES
 (2, 'stripe', @c + INTERVAL 5 DAY, 'Invoice Payment', 50, 0),
 (3, 'stripe', @c - INTERVAL 5 DAY, 'Invoice Payment', 30, 0),
 (3, 'stripe', @c + INTERVAL 3 DAY, 'Invoice Payment', 50, 0),
 (5, '', @c + INTERVAL 86399 SECOND, 'Applied Debit Note for Late Fees', 0, 5),
 (5, '', @c + INTERVAL 2 DAY, 'Applied Credit Note', 45, 0),
 (11, 'stripe', @c + INTERVAL 86399 SECOND, 'Invoice Payment', 17, 0),
 (22, 'stripe', @c + INTERVAL 1 DAY, 'Invoice Payment', 35, 0),
 (22, 'stripe', @c + INTERVAL 4 DAY, 'Refund', 0, 35),
 (25, 'banktransfer', @c - INTERVAL 2 DAY, 'Invoice Payment', 12, 0),
 (26, 'paypal', @m - INTERVAL 6 MONTH + INTERVAL 3 DAY, 'Invoice Payment', 120, 0),
 (26, '', @m - INTERVAL 6 MONTH + INTERVAL 3 DAY, 'Applied Debit Note for Invoice Overpayment Credited to Client Account', 0, 20),
 (27, 'paypal', @m - INTERVAL 6 MONTH + INTERVAL 3 DAY, 'Invoice Payment', 110, 0),
 (30, 'paypal', @m - INTERVAL 4 MONTH + INTERVAL 2 DAY, 'Invoice Payment', 90, 0),
 (30, 'paypal', @m - INTERVAL 3 MONTH, 'Reversed', 0, 90),
 (31, 'paypal', @m - INTERVAL 6 MONTH + INTERVAL 1 DAY, 'Invoice Payment', 15, 0),
 (31, 'paypal', @m - INTERVAL 2 MONTH, 'Refund', 0, 15),
 (32, '', @m - INTERVAL 7 MONTH, 'Applied Credit Note funded by Client Credit', 21, 0),
 (33, 'credit', @c - INTERVAL 3 DAY, 'Credit Applied', 5, 0),
 (34, 'banktransfer', @m - INTERVAL 9 MONTH, 'Invoice Payment', 14, 0),
 (35, 'banktransfer', @m, 'Invoice Payment', 19, 0),
 (36, 'banktransfer', @c - INTERVAL 6 DAY, 'Invoice Payment', 27, 0),
 (36, 'credit', @c + INTERVAL 3 DAY, 'Credit Applied', 5, 0), -- not a payment, 5 leaves it out
 (40, 'banktransfer', @m - INTERVAL 9 MONTH, 'Invoice Payment', 13, 0),
 (41, '', @m - INTERVAL 9 MONTH, 'Applied Debit Note for Late Fees', 0, 7),
 (41, '', @m - INTERVAL 9 MONTH + INTERVAL 5 DAY, 'Applied Credit Note', 77, 0);
CREATE TABLE tblcredit (id INT AUTO_INCREMENT PRIMARY KEY, clientid INT, relid INT, date DATE, description TEXT, amount DECIMAL(16,2));
INSERT INTO tblcredit (clientid, relid, date, description, amount) VALUES
 (1, 12, @c + INTERVAL 1 DAY, 'Credit Applied to Invoice #12', -25),
 (1, 13, @c, 'Credit Applied to Invoice #13', -20),
 (1, 14, @c - INTERVAL 4 DAY, 'Credit Applied to Invoice #14', -15),
 (1, 14, @c + INTERVAL 1 DAY, 'Credit Removed from Invoice #14', 15),
 (1, 39, @m - INTERVAL 8 MONTH, 'Credit Applied to Invoice #39', -11),
 (1, 43, @m - INTERVAL 2 MONTH, 'Credit Applied to Invoice #43', -16),
 (1, 26, @m - INTERVAL 6 MONTH, 'Invoice #26 Overpayment', 20),
 (2, 0, @c, 'Prepayment', 40),
 (2, 4, @c + INTERVAL 1 DAY, 'Correction', -40), -- not credit used on invoice 4
 (4, 0, @m, 'Prepayment', 8);
CREATE TABLE tblhosting (id INT, domainstatus VARCHAR(20), termination_date DATE NULL);
INSERT INTO tblhosting VALUES (1, 'Active', '0000-00-00'), (2, 'Suspended', '0000-00-00'), (11, 'Terminated', @c), (12, 'Cancelled', @m), (13, 'Cancelled', '0000-00-00'),
 (14, 'Terminated', NULL), (15, 'Fraud', @c), (16, 'Active', '2020-01-01'), (17, 'Cancelled', @c);
CREATE TABLE tblhostingaddons (id INT, status VARCHAR(20), termination_date DATE NULL);
INSERT INTO tblhostingaddons VALUES (1, 'Active', '0000-00-00'), (11, 'Active', '0000-00-00'), (21, 'Terminated', @c);
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, description TEXT, amount DECIMAL(16,2), taxed INT, duedate DATE NULL);
SET @half = CONCAT('(', DATE_FORMAT(@c - INTERVAL 49 DAY, '%d/%m/%Y'), ' - ', DATE_FORMAT(@c + INTERVAL 50 DAY, '%d/%m/%Y'), ')'); -- 50 of 100 days after the closing day
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount, taxed, duedate) VALUES
 (1, 'Hosting', 1, 'Starter - one.test', 100, 0, '2020-01-01'),
 (17, 'Invoice', 1, 'Invoice #1', 100, 0, '2020-01-01'),
 (18, 'AddFunds', 0, 'Add Funds', 500, 0, '2020-01-01'),
 (60, 'Hosting', 1, CONCAT('Starter (Linux) - one.test ', @half, '\nDisk: 10 GB'), 200, 0, '2020-01-01'),
 (60, 'Item', 1, CONCAT('Consulting ', @half), 900, 0, '2020-01-01'),
 (61, 'Domain', 5, CONCAT('Domain Renewal - early.test - 1 Year/s (', DATE_FORMAT(@c + INTERVAL 10 DAY, '%d.%m.%Y'), ' - ', DATE_FORMAT(@c + INTERVAL 109 DAY, '%d.%m.%Y'), ')'), 51, 0, '2020-01-01'),
 (62, 'Domain', 6, CONCAT('Domain Renewal - twoyears.test - 2 Year/s (', DATE_FORMAT(@c - INTERVAL 9 DAY, '%d-%m-%Y'), ' - ', DATE_FORMAT(@y + INTERVAL 10 DAY, '%d-%m-%Y'), ')'),
  DATEDIFF(@y + INTERVAL 10 DAY, @c) + 10, 0, '2020-01-01'), -- 1.00 a day
 (62, 'Domain', 7, CONCAT('Domain Renewal - nextyear.test (', DATE_FORMAT(@y + INTERVAL 5 DAY, '%d/%m/%Y'), ' - ', DATE_FORMAT(@y + INTERVAL 14 DAY, '%d/%m/%Y'), ')'), 10, 0, '2020-01-01'),
 (63, 'Hosting', 1, CONCAT('Over (', DATE_FORMAT(@c - INTERVAL 30 DAY, '%d/%m/%Y'), ' - ', DATE_FORMAT(@c, '%d/%m/%Y'), ')'), 900, 0, '2020-01-01'),
 (63, 'Hosting', 2, CONCAT('One day (', DATE_FORMAT(@m, '%d/%m/%Y'), ' - ', DATE_FORMAT(@m, '%d/%m/%Y'), ')'), 3, 0, '2020-01-01'),
 (63, 'Hosting', 1, CONCAT('Backwards (', DATE_FORMAT(@m + INTERVAL 9 DAY, '%d/%m/%Y'), ' - ', DATE_FORMAT(@m + INTERVAL 2 DAY, '%d/%m/%Y'), ')'), 900, 0, '2020-01-01'),
 (64, 'Hosting', 2, CONCAT('Pro ', @half), 100, 0, '2020-02-01'),
 (64, 'PromoHosting', 2, 'Promotional Code: HALF', -50, 0, '2020-02-01'),
 (64, 'PromoHosting', 2, 'Promotional Code: another period', -7, 0, '2020-03-01'),
 (64, 'PromoHosting', 3, 'Promotional Code: another service', -9, 0, '2020-02-01'),
 (64, 'DomainRegister', 8, CONCAT('Domain Registration ', @half), 40, 0, '2020-02-01'),
 (64, 'PromoDomain', 8, 'Promotional Code: HALF', -20, 0, '2020-02-01'),
 (64, 'Addon', 1, CONCAT('Backup ', @half), 60, 0, '2020-02-01'),
 (64, 'PromoAddon', 1, 'Promotional Code: HALF', -30, 0, '2020-02-01'),
 (64, 'Hosting', 1, CONCAT('Free with a code ', @half), 30, 0, '2020-02-01'),
 (64, 'PromoHosting', 1, 'Promotional Code: FREE', -30, 0, '2020-02-01'),
 (65, 'Hosting', 1, CONCAT('Taxed ', @half), 121, 1, '2020-01-01'),
 (65, 'Hosting', 2, CONCAT('Not taxed ', @half), 80, 0, '2020-01-01'),
 (66, 'Hosting', 11, CONCAT('Terminated on the closing day ', @half), 900, 0, '2020-01-01'),
 (66, 'Hosting', 12, CONCAT('Cancelled the day after ', @half), 24, 0, '2020-01-01'),
 (66, 'Hosting', 13, CONCAT('Cancelled, no date ', @half), 26, 0, '2020-01-01'),
 (66, 'Hosting', 14, CONCAT('Terminated, no date ', @half), 28, 0, '2020-01-01'),
 (66, 'Hosting', 15, CONCAT('Fraud ', @half), 900, 0, '2020-01-01'),
 (66, 'Hosting', 16, CONCAT('Active again ', @half), 32, 0, '2020-01-01'),
 (66, 'Hosting', 17, CONCAT('Cancelled on the closing day ', @half), 900, 0, '2020-01-01'),
 (66, 'Addon', 11, CONCAT('Add-on 11 is not service 11 ', @half), 34, 0, '2020-01-01'),
 (66, 'Addon', 21, CONCAT('Terminated add-on ', @half), 900, 0, '2020-01-01'),
 (66, 'Hosting', 21, CONCAT('Deleted service, same id as the add-on ', @half), 36, 0, '2020-01-01'),
 (66, 'Domain', 11, CONCAT('Domain 11 is not service 11 ', @half), 38, 0, '2020-01-01'),
 (66, 'DomainTransfer', 9, 'Domain Transfer - no period', 900, 0, '2020-01-01'),
 (66, 'DomainTransfer', 10, CONCAT('Domain Transfer ', @half), 42, 0, '2020-01-01'),
 (67, 'Hosting', 1, CONCAT('Not paid ', @half), 900, 0, '2020-01-01'),
 (68, 'Hosting', 1, CONCAT('Paid after the closing day ', @half), 900, 0, '2020-01-01'),
 (69, 'Hosting', 1, CONCAT('Refunded on the closing day ', @half), 900, 0, '2020-01-01'),
 (70, 'Hosting', 1, CONCAT('Refunded the day after ', @half), 44, 0, '2020-01-01'),
 (71, 'Hosting', 1, CONCAT('Euro ', @half), 10.01, 0, '2020-01-01'),
 (72, 'Hosting', 1, 'No period on the line', 900, 0, '2020-01-01'),
 (72, 'PromoHosting', 2, 'Promotional Code: another invoice', -4, 0, '2020-02-01');
