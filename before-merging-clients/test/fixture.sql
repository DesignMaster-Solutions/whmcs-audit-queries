-- Synthetic data only: the few WHMCS columns these queries read. Names, mailboxes and tax IDs are made up.
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code VARCHAR(5));
CREATE TABLE tblclients (id INT PRIMARY KEY, firstname VARCHAR(50), lastname VARCHAR(50), email VARCHAR(100), tax_id VARCHAR(30),
  currency INT, credit DECIMAL(16,2), status VARCHAR(10), datecreated DATE);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domainstatus VARCHAR(20));
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, status VARCHAR(30));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, total DECIMAL(16,2), status VARCHAR(20));
CREATE TABLE tblpaymethods (id INT PRIMARY KEY, userid INT, deleted_at DATETIME NULL);
CREATE TABLE tbltickets (id INT PRIMARY KEY, userid INT, status VARCHAR(20));
CREATE TABLE tblusers (id INT PRIMARY KEY, email VARCHAR(100));
CREATE TABLE tblusers_clients (id INT PRIMARY KEY, auth_user_id INT, client_id INT, owner INT, last_login DATETIME NULL);

INSERT INTO tblcurrencies VALUES (1, 'USD'), (2, 'EUR');
INSERT INTO tblclients VALUES
 (90,  'Lee',  'Moss', 'two@agency.example',        '',            1, 0.00,  'Active',   '2020-01-05'), -- query 4: one mailbox, two names,
 (91,  'Max',  'Orr',  'two+orr@agency.example',    '',            1, 9.00,  'Active',   '2020-01-06'), -- listed last although the IDs are lower
 (101, 'Ana',  'Reed', 'ana.reed@gmail.com',        '',            1, 0.00,  'Active',   '2021-03-01'), -- queries 1, 2, 4: the pair in the SET line
 (102, 'ana ', 'REED', 'AnaReed+new@googlemail.com', '',           1, 25.50, 'Inactive', '2023-07-09'),
 (103, 'Bo',   'Cole', 'bo@one.example',            '12-345.678',  1, 0.00,  'Active',   '2022-01-01'), -- query 4: only the tax ID matches
 (104, 'Bo',   'Cole', 'office@two.example',        '12345678',    1, 0.00,  'Active',   '2022-02-01'),
 (105, 'Cy',   'Dunn', 'cy@three.example',          '',            1, 0.00,  'Active',   '2022-03-01'), -- query 3: two currencies, no money waiting
 (106, 'Cy',   'Dunn', 'cy+eu@three.example',       '',            2, 0.00,  'Active',   '2022-04-01'),
 (107, 'Di',   'Eck',  '',                          '000.000',     1, 5.00,  'Active',   '2022-05-01'), -- no e-mail and a placeholder tax ID:
 (108, 'Di',   'Eck',  '',                          '000000',      2, 0.00,  'Active',   '2022-06-01'), -- nothing says these two are one client
 (109, 'Ed',   'Fox',  'e.fox@four.example',        '',            1, 7.00,  'Active',   '2022-07-01'), -- a dot counts outside Gmail
 (110, 'Ed',   'Fox',  'efox@four.example',         '',            2, 0.00,  'Active',   '2022-08-01'),
 (111, 'Flo',  'Gray', 'flo@five.example',          '',            1, 0.00,  'Active',   '2022-09-01'), -- duplicate, but no credit and nothing unpaid
 (112, 'Flo',  'Gray', 'flo+b@five.example',        '',            1, 0.00,  'Active',   '2022-10-01');

INSERT INTO tblhosting VALUES (1, 101, 'Active'), (2, 101, 'Suspended'), (3, 101, 'Terminated'), (4, 104, 'Active');
INSERT INTO tbldomains VALUES (1, 101, 'Active'), (2, 102, 'Grace'), (3, 102, 'Expired'), (4, 102, 'Transferred Away');
INSERT INTO tblinvoices VALUES (1, 101, 40.00, 'Unpaid'), (2, 101, 15.00, 'Unpaid'), (3, 101, 99.00, 'Paid'),
 (4, 103, 10.00, 'Unpaid'), (5, 111, 10.00, 'Cancelled');
INSERT INTO tblpaymethods VALUES (1, 102, NULL), (2, 102, '2024-01-01 00:00:00');
INSERT INTO tbltickets VALUES (1, 102, 'Open'), (2, 102, 'Closed'), (3, 101, 'Closed');
INSERT INTO tblusers VALUES (1, 'ana.reed@gmail.com'), (2, 'helper@agency.example');
INSERT INTO tblusers_clients VALUES (1, 1, 101, 1, '2026-01-02 10:00:00'), (2, 2, 101, 0, NULL); -- nobody logs in to 102
