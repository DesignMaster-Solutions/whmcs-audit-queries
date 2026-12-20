-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
SET SESSION sql_mode = ''; -- WHMCS stores an empty date as 0000-00-00, which strict mode refuses to insert
CREATE TABLE tblclients (id INT PRIMARY KEY);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), domainstatus VARCHAR(20), nextduedate DATE, billingcycle VARCHAR(20), amount DECIMAL(16,2));
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(100));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, userid INT, hostingid INT, addonid INT, name VARCHAR(100), status VARCHAR(20), nextduedate DATE, billingcycle VARCHAR(20), recurring DECIMAL(16,2));
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), status VARCHAR(20), donotrenew INT, nextduedate DATE, recurringamount DECIMAL(16,2));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, status VARCHAR(20));
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT);

INSERT INTO tblclients VALUES (1), (2), (3);

INSERT INTO tblhosting VALUES
 (1,  1, 'cancelled.example', 'Active',    CURDATE() - INTERVAL 40 DAY, 'Monthly',      10.00), -- only a cancelled invoice: query 1
 (2,  1, 'open.example',      'Active',    CURDATE() - INTERVAL 5 DAY,  'Monthly',      10.00), -- Unpaid invoice open: healthy
 (3,  1, 'pending.example',   'Active',    CURDATE() - INTERVAL 5 DAY,  'Monthly',      10.00), -- Payment Pending: healthy
 (4,  1, 'off.example',       'Suspended', CURDATE() - INTERVAL 40 DAY, 'Monthly',      10.00), -- not Active: ignored
 (5,  1, 'free.example',      'Active',    '0000-00-00',                'Free Account',  5.00), -- free account: ignored
 (6,  2, 'onetime.example',   'Active',    '0000-00-00',                'One Time',     50.00), -- one time: ignored
 (7,  2, 'nodate.example',    'Active',    '0000-00-00',                'Annually',    120.00), -- empty date: query 2
 (8,  2, 'nulldate.example',  'Active',    NULL,                        'Monthly',      12.00), -- NULL date: query 2
 (9,  2, 'typo.example',      'Active',    CURDATE() + INTERVAL 36 YEAR,'Monthly',      15.00), -- decades away: query 3
 (10, 2, 'triennial.example', 'Active',    CURDATE() + INTERVAL 3 YEAR, 'Triennially', 300.00), -- paid three years ahead: healthy
 (11, 2, 'zero.example',      'Active',    CURDATE() - INTERVAL 40 DAY, 'Monthly',       0.00), -- no price: ignored
 (12, 3, 'sameid.example',    'Active',    CURDATE() - INTERVAL 9 DAY,  'Monthly',      20.00); -- the open invoice is for add-on 12, not service 12: query 1

INSERT INTO tbladdons VALUES (1, 'Daily Backup');

INSERT INTO tblhostingaddons VALUES
 (12, 3, 12, 0, 'Dedicated IP', 'Active',    CURDATE() - INTERVAL 9 DAY,   'Monthly',   4.00), -- Unpaid invoice open: healthy
 (21, 1, 2,  1, '',             'Active',    CURDATE() - INTERVAL 30 DAY,  'Monthly',   3.00), -- no invoice, name lives in tbladdons: query 1
 (22, 1, 2,  1, '',             'Active',    '0000-00-00',                 'Monthly',   3.00), -- empty date: query 2
 (23, 1, 2,  1, '',             'Active',    CURDATE() + INTERVAL 36 YEAR, 'Monthly',   3.00), -- decades away: query 3
 (24, 1, 2,  0, 'Setup help',   'Active',    '0000-00-00',                 'onetime',  30.00), -- one time: ignored
 (25, 3, 99, 0, 'Old SSL',      'Active',    CURDATE() + INTERVAL 20 DAY,  'Annually', 25.00), -- service 99 deleted, client still here: query 4
 (26, 9, 98, 1, '',             'Active',    CURDATE() - INTERVAL 8 YEAR,  'Monthly',   3.00), -- service and client deleted: queries 1 and 4
 (27, 3, 99, 0, 'Gone',         'Cancelled', CURDATE() - INTERVAL 8 YEAR,  'Monthly',   3.00); -- service deleted, add-on cancelled: handled

INSERT INTO tbldomains VALUES
 (31, 1, 'lapsed.example',  'Active', 0, CURDATE() - INTERVAL 12 DAY, 15.00), -- no invoice: query 1
 (32, 1, 'letgo.example',   'Active', 1, CURDATE() - INTERVAL 12 DAY, 15.00), -- Do Not Renew: ignored
 (33, 2, 'renewal.example', 'Active', 0, CURDATE() - INTERVAL 3 DAY,  15.00), -- renewal invoice open: healthy
 (34, 2, 'undated.example', 'Active', 0, '0000-00-00',                15.00), -- empty date: query 2
 (35, 2, 'tenyear.example', 'Active', 0, CURDATE() + INTERVAL 9 YEAR, 15.00); -- registered for ten years: healthy

INSERT INTO tblinvoices VALUES (101, 'Cancelled'), (102, 'Unpaid'), (103, 'Payment Pending'), (112, 'Unpaid'), (133, 'Unpaid');
INSERT INTO tblinvoiceitems (invoiceid, type, relid) VALUES
 (101, 'Hosting', 1), (102, 'Hosting', 2), (103, 'Hosting', 3), (112, 'Addon', 12), (133, 'Domain', 33);
