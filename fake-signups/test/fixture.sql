-- Synthetic data only: the few WHMCS columns these queries read. IPs are documentation ranges, mailboxes are example domains.
CREATE TABLE tblclients (id INT PRIMARY KEY, firstname VARCHAR(50), lastname VARCHAR(50), email VARCHAR(100), ip VARCHAR(45), datecreated DATE, status VARCHAR(10));
CREATE TABLE tblorders (id INT PRIMARY KEY, userid INT, date DATETIME, ipaddress VARCHAR(45));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20));
CREATE TABLE tblgatewaylog (id INT AUTO_INCREMENT PRIMARY KEY, date DATETIME, gateway VARCHAR(20), result VARCHAR(50));

INSERT INTO tblclients VALUES
 (101, 'Ann',   'Reed',  'wave+a1@example.com',        '203.0.113.9',  '2026-03-01', 'Inactive'), -- query 1: three names, one mailbox
 (102, 'Bob',   'Stone', 'Wave+b2@example.com',        '203.0.113.9',  '2026-03-01', 'Inactive'), -- capital letter, same mailbox
 (103, 'Cid',   'Moss',  'wave@example.com',           '203.0.113.9',  '2026-03-01', 'Active'),   -- no +tag, still the same mailbox
 (104, 'Dan',   'Lopez', 'bot.net+1@gmail.com',        '198.51.100.1', '2026-03-05', 'Inactive'), -- query 1: Lopez twice, but every one is a +tag with its own first name
 (105, 'Eve',   'Lopez', 'botnet+2@gmail.com',         '198.51.100.2', '2026-03-06', 'Inactive'), -- Gmail ignores dots
 (106, 'Fay',   'Young', 'b.otnet+3@gmail.com',        '198.51.100.3', '2026-03-07', 'Inactive'),
 (107, 'Gus',   'Hart',  'gus@example.org',            '198.51.100.4', '2026-03-08', 'Active'),   -- one person, second account: a duplicate, not a fake
 (108, 'Gus',   'Hart',  'gus+shop@example.org',       '198.51.100.4', '2026-03-09', 'Active'),
 (109, 'Hal',   'North', 'office.a@example.net',       '198.51.100.5', '2026-03-10', 'Active'),   -- dots count outside Gmail: two mailboxes
 (110, 'Ida',   'West',  'officea+x@example.net',      '198.51.100.6', '2026-03-10', 'Active'),
 (111, 'Jon',   'Park',  'jon@example.com',            '192.0.2.50',   '2026-04-02', 'Active'),   -- query 2: ordered from one IP on signup day, logged in elsewhere since
 (112, 'Kim',   'Vale',  'kim@example.com',            '192.0.2.51',   '2026-04-02', 'Active'),
 (113, 'Lee',   'Webb',  'lee@example.com',            '192.0.2.52',   '2026-04-02', 'Active'),
 (114, 'Mia',   'Cole',  'mia@example.com',            '192.0.2.77',   '2026-04-03', 'Active'),   -- same last-login IP, different IPs when they signed up: healthy
 (115, 'Ned',   'Dale',  'ned@example.com',            '192.0.2.77',   '2026-04-03', 'Active'),
 (116, 'Oda',   'Finn',  'oda@example.com',            '192.0.2.77',   '2026-04-03', 'Active'),
 (117, 'Pia',   'Gray',  'pia@example.com',            '192.0.2.90',   '2026-04-04', 'Active'),   -- two accounts and three orders from one IP: under three signups
 (118, 'Quin',  'Hale',  'quin@example.com',           '192.0.2.90',   '2026-04-04', 'Active');

INSERT INTO tblorders VALUES
 (1,  101, '2026-03-01 10:00:00', '203.0.113.9'), (2,  102, '2026-03-01 10:04:00', '203.0.113.9'), (3, 102, '2026-03-01 10:06:00', '203.0.113.9'),
 (4,  103, '2026-03-20 09:00:00', '203.0.113.9'),                                                          -- 103 ordered weeks later: query 2 stays at two there
 (5,  111, '2026-04-02 08:00:00', '192.0.2.200'), (6,  112, '2026-04-02 08:05:00', '192.0.2.200'), (7, 113, '2026-04-02 23:59:00', '192.0.2.200'),
 (8,  114, '2026-04-03 08:00:00', '192.0.2.1'),   (9,  115, '2026-04-03 08:00:00', '192.0.2.2'),   (10, 116, '2026-04-03 08:00:00', '192.0.2.3'),
 (11, 117, '2026-04-04 08:00:00', '192.0.2.90'),  (12, 117, '2026-04-04 08:10:00', '192.0.2.90'),  (13, 118, '2026-04-04 08:20:00', '192.0.2.90'),
 (14, 104, '2026-03-05 08:00:00', ''),            (15, 105, '2026-03-06 08:00:00', '');

INSERT INTO tblinvoices VALUES (1, 101, 'Unpaid'), (2, 102, 'Cancelled'), (3, 103, 'Paid'), (4, 103, 'Paid'), (5, 103, 'Refunded');

INSERT INTO tblgatewaylog (date, gateway, result) VALUES
 ('2026-03-01 10:00:00', 'stripe', 'Declined'), ('2026-03-01 10:01:00', 'stripe', 'Declined'), ('2026-03-01 10:02:00', 'stripe', 'Declined'),
 ('2026-03-01 10:03:00', 'stripe', 'Declined'), ('2026-03-01 10:04:00', 'stripe', 'Failed'),   ('2026-03-01 10:05:00', 'stripe', 'Success'),   -- five declines: query 3
 ('2026-03-01 10:06:00', 'paypal', 'Failed'),                                                                                                 -- one on another gateway: healthy
 ('2026-03-02 10:00:00', 'stripe', 'Declined'), ('2026-03-02 11:00:00', 'stripe', 'Declined'), ('2026-03-02 12:00:00', 'stripe', 'Declined'),
 ('2026-03-02 13:00:00', 'stripe', 'Declined'), ('2026-03-02 14:00:00', 'stripe', 'Success');                                                  -- four: under the line
