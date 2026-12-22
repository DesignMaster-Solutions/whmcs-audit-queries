-- Synthetic data. Only the columns the queries read. invoicenum is latin1 on purpose: older installs still have it that way.
CREATE TABLE tblconfiguration (setting VARCHAR(64), value MEDIUMTEXT) DEFAULT CHARSET = utf8mb3 COLLATE = utf8mb3_unicode_ci;
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, invoicenum TEXT CHARACTER SET latin1, date DATE, datepaid DATETIME, total DECIMAL(10,2), status TEXT);

INSERT INTO tblconfiguration VALUES
 ('TaxCustomInvoiceNumbering', 'on'), ('TaxCustomInvoiceNumberFormat', 'F{YEAR}{MONTH}{DAY}-{NUMBER}/A'), ('TaxNextCustomInvoiceNumber', '7'),
 ('SequentialInvoiceNumbering', '1'), ('SequentialInvoiceNumberFormat', 'F{YEAR}{MONTH}{DAY}-{NUMBER}/A'), ('SequentialInvoiceNumberValue', '12');

INSERT INTO tblinvoices VALUES
 (90, 1, '', '2026-01-01', '2026-01-05 10:00:00', 20.00, 'Paid'),              -- paid before numbering started: healthy
 (100, 1, 'INV-2026-0009', '2026-02-01', '2026-02-02 10:00:00', 20.00, 'Paid'),
 (101, 2, 'INV-2026-0008', '2026-02-03', '2026-02-04 10:00:00', 20.00, 'Paid'),   -- numbers do not follow the invoice IDs
 (102, 3, 'INV-2026-0010', '2026-02-05', '2026-02-06 10:00:00', 20.00, 'Paid'),   -- 0009 to 0010: no gap
 (103, 4, 'INV-2026-0010', '2026-02-05', '2026-02-06 10:00:01', 20.00, 'Paid'),   -- same second, same number
 (104, 5, 'INV-2026-0014', '2026-02-07', '2026-02-08 10:00:00', 20.00, 'Refunded'), -- 11, 12 and 13 are missing
 (105, 5, 'INV-2027-0001', '2027-01-02', '2027-01-03 10:00:00', 20.00, 'Paid'),   -- new series starts at 1: no gap
 (106, 5, 'INV-2027-0003', '2027-01-04', '2027-01-05 10:00:00', 20.00, 'Paid'),   -- 0002 is missing
 (107, 5, 'INV-2027-0003', '2027-01-04', NULL, 20.00, 'Draft'),                   -- draft: does not make a repeat
 (110, 6, '', '2026-03-01', '2026-03-02 10:00:00', 35.00, 'Paid'),               -- paid with no number
 (111, 6, '', '2026-03-01', NULL, 35.00, 'Unpaid'),                              -- not paid yet: healthy
 (112, 6, '', '2026-03-01', '2026-03-02 10:00:00', 0.00, 'Paid'),                -- nothing to pay: left out
 (113, 6, '', '2026-03-01', '2026-03-02 10:00:00', 35.00, 'Cancelled'),          -- not Paid: left out
 (115, 6, 'OLD-A', '2026-03-05', NULL, 20.00, 'Unpaid'),                         -- repeated, no digits at the end
 (116, 7, 'OLD-A', '2026-03-05', NULL, 20.00, 'Cancelled'),
 (120, 7, CONCAT('F', DATE_FORMAT(CURDATE(), '%Y%m%d'), '-6/A'), '2026-04-01', NULL, 20.00, 'Unpaid'),                         -- below both counters
 (121, 7, CONCAT('F', DATE_FORMAT(CURDATE(), '%Y%m%d'), '-7/A'), '2026-04-01', NULL, 20.00, 'Unpaid'),                         -- exactly the next custom number
 (122, 8, CONCAT('F', DATE_FORMAT(CURDATE(), '%Y%m%d'), '-8/A'), '2026-04-02', '2026-04-02 10:00:00', 20.00, 'Paid'),
 (123, 8, CONCAT('F', DATE_FORMAT(CURDATE(), '%Y%m%d'), '-12/A'), '2026-04-03', '2026-04-03 10:00:00', 20.00, 'Paid'),         -- ahead of both counters
 (124, 8, CONCAT('F', DATE_FORMAT(CURDATE(), '%Y%m%d'), '-90/B'), '2026-04-03', '2026-04-03 10:00:00', 20.00, 'Paid'),         -- other suffix
 (125, 8, CONCAT('G', DATE_FORMAT(CURDATE(), '%Y%m%d'), '-91/A'), '2026-04-03', '2026-04-03 10:00:00', 20.00, 'Paid'),         -- other prefix
 (126, 8, CONCAT('F', DATE_FORMAT(CURDATE(), '%Y%m%d'), '-9x/A'), '2026-04-03', '2026-04-03 10:00:00', 20.00, 'Paid');         -- not a number
