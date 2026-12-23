-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like query 1.
CREATE TABLE tblclients (id INT PRIMARY KEY, credit DECIMAL(16,2));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20), duedate DATE, total DECIMAL(16,2));
CREATE TABLE tblaccounts (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, gateway VARCHAR(50), amountin DECIMAL(16,2), amountout DECIMAL(16,2));
CREATE TABLE tblcredit (id INT AUTO_INCREMENT PRIMARY KEY, clientid INT, description TEXT, amount DECIMAL(16,2));

INSERT INTO tblclients VALUES
 (1, 150.00),  -- covers the two oldest overdue invoices, not the third: query 1 twice
 (2,  30.00),  -- covers what is left of a part-paid invoice: query 1
 (3,   0.00),  -- overdue, no credit: ignored
 (4, 500.00),  -- only a future and a cancelled invoice: ignored
 (5,  40.00),  -- credit too small for the overdue invoice: ignored
 (6, 100.00),  -- overpayment credit with no money above the total: query 2
 (7,  30.00),  -- real overpayment: ignored
 (8,   0.00),  -- phantom credit already removed: ignored
 (9,  25.00),  -- phantom credit partly spent: query 2 with what is left
 (10, 92.00),  -- balance 42.00 above its log: query 3
 (11, 20.00),  -- balance with no log at all (imported): query 3
 (12,  0.00),  -- added and removed through WHMCS: ignored
 (13, 30.00);  -- covers what a WHMCS 9 credit note left open, late fee included: query 1

INSERT INTO tblinvoices VALUES
 (101, 1, 'Unpaid',    CURDATE() - INTERVAL 20 DAY,  50.00),
 (102, 1, 'Overdue',   CURDATE() - INTERVAL 10 DAY,  60.00),
 (103, 1, 'Unpaid',    CURDATE() - INTERVAL 5 DAY,   80.00),
 (201, 2, 'Unpaid',    CURDATE() - INTERVAL 8 DAY,  100.00),
 (301, 3, 'Unpaid',    CURDATE() - INTERVAL 8 DAY,  100.00),
 (401, 4, 'Unpaid',    CURDATE() + INTERVAL 5 DAY,   70.00),
 (402, 4, 'Cancelled', CURDATE() - INTERVAL 30 DAY,  70.00),
 (501, 5, 'Unpaid',    CURDATE() - INTERVAL 8 DAY,  100.00),
 (601, 6, 'Paid',      CURDATE() - INTERVAL 40 DAY, 100.00),
 (701, 7, 'Paid',      CURDATE() - INTERVAL 40 DAY,  50.00),
 (801, 8, 'Paid',      CURDATE() - INTERVAL 40 DAY,  60.00),
 (901, 9, 'Cancelled', CURDATE() - INTERVAL 40 DAY,  90.00),
 (902, 9, 'Paid',      CURDATE() - INTERVAL 20 DAY,  65.00),
 (131, 13, 'Unpaid',   CURDATE() - INTERVAL 8 DAY,  100.00);

INSERT INTO tblaccounts (invoiceid, gateway, amountin, amountout) VALUES
 (201, 'stripe', 80.00, 0.00),
 (601, 'stripe', 100.00, 0.00),
 (701, 'paypal', 80.00, 0.00),
 (801, 'stripe', 60.00, 0.00),
 (901, 'stripe', 90.00, 0.00),
 (902, 'credit', 65.00, 0.00),  -- paid with credit: not gateway money
 (131, '', 75.00, 0.00), (131, '', 0.00, 4.00);  -- WHMCS 9 notes: 75 of credit applied, late fee of 4

INSERT INTO tblcredit (clientid, description, amount) VALUES
 (1, 'Credit Added', 150.00), (2, 'Credit Added', 30.00), (4, 'Credit Added', 500.00), (5, 'Credit Added', 40.00),
 (6, 'Invoice #601 Overpayment', 100.00),
 (7, 'Invoice #701 Overpayment', 30.00),
 (8, 'Invoice #801 Overpayment', 60.00), (8, 'Credit Removed - phantom overpayment reversed', -60.00),
 (9, 'Invoice #901 Overpayment', 90.00), (9, 'Credit Applied to Invoice #902', -65.00),
 (10, 'Credit Added', 50.00),
 (12, 'Credit Added', 30.00), (12, 'Credit Removed', -30.00),
 (13, 'Credit Added', 30.00);
