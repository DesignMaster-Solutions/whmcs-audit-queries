-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
CREATE TABLE tblclients (id INT PRIMARY KEY, status VARCHAR(20), overideduenotices TINYINT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, date DATE, duedate DATE, total DECIMAL(10,2), credit DECIMAL(10,2), status VARCHAR(20));
CREATE TABLE tblaccounts (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, amountin DECIMAL(10,2));

INSERT INTO tblclients VALUES (1, 'Closed', 0), (2, 'Active', 0), (3, 'Inactive', 0), (4, 'Inactive', 1);

INSERT INTO tblinvoices VALUES
 (101, 1, CURDATE() - INTERVAL 44 DAY,  CURDATE() - INTERVAL 30 DAY,  10.00, 0.00, 'Unpaid'),          -- closed client: query 1
 (102, 1, CURDATE() - INTERVAL 34 DAY,  CURDATE() - INTERVAL 20 DAY,  12.00, 0.00, 'Payment Pending'), -- closed client: query 1
 (103, 1, CURDATE() - INTERVAL 44 DAY,  CURDATE() - INTERVAL 30 DAY,  10.00, 0.00, 'Paid'),            -- settled: healthy
 (104, 1, CURDATE() - INTERVAL 44 DAY,  CURDATE() - INTERVAL 30 DAY,  10.00, 0.00, 'Cancelled'),       -- cancelled: healthy
 (201, 2, CURDATE() - INTERVAL 414 DAY, CURDATE() - INTERVAL 400 DAY, 50.00, 0.00, 'Unpaid'),          -- over a year, part paid twice: query 2
 (202, 2, CURDATE() - INTERVAL 814 DAY, CURDATE() - INTERVAL 800 DAY, 40.00, 5.00, 'Unpaid'),          -- over a year, credit applied: query 2
 (203, 2, CURDATE() - INTERVAL 379 DAY, CURDATE() - INTERVAL 365 DAY, 50.00, 0.00, 'Unpaid'),          -- exactly 365 days: not yet
 (204, 2, CURDATE() - INTERVAL 514 DAY, CURDATE() - INTERVAL 500 DAY, 50.00, 0.00, 'Paid'),            -- old but paid: healthy
 (205, 2, CURDATE() - INTERVAL 134 DAY, CURDATE() - INTERVAL 120 DAY, 50.00, 0.00, 'Unpaid'),          -- 120 days, active client: healthy
 (301, 3, CURDATE() - INTERVAL 134 DAY, CURDATE() - INTERVAL 120 DAY, 20.00, 0.00, 'Unpaid'),          -- inactive, still reminded: query 3
 (302, 4, CURDATE() - INTERVAL 214 DAY, CURDATE() - INTERVAL 200 DAY, 25.00, 0.00, 'Unpaid'),          -- inactive, notices off: query 3
 (303, 3, CURDATE() - INTERVAL 104 DAY, CURDATE() - INTERVAL 90 DAY,  20.00, 0.00, 'Unpaid'),          -- exactly 90 days: not yet
 (401, 2, CURDATE() - INTERVAL 5 DAY,   CURDATE() - INTERVAL 35 DAY,  30.00, 0.00, 'Unpaid'),          -- due before created: query 4
 (402, 2, CURDATE() - INTERVAL 5 DAY,   CURDATE() - INTERVAL 35 DAY,  0.00,  0.00, 'Unpaid'),          -- same, but nothing owed: ignored
 (403, 2, CURDATE() - INTERVAL 5 DAY,   CURDATE() - INTERVAL 5 DAY,   30.00, 0.00, 'Unpaid'),          -- due the day it was created: healthy
 (404, 2, CURDATE() - INTERVAL 5 DAY,   CURDATE() - INTERVAL 35 DAY,  30.00, 0.00, 'Paid');            -- already paid: healthy

INSERT INTO tblaccounts (invoiceid, amountin) VALUES (201, 10.00), (201, 5.00), (204, 50.00);
