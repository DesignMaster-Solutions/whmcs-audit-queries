-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
CREATE TABLE tblemailtemplates (id INT AUTO_INCREMENT PRIMARY KEY, type TEXT, name TEXT, disabled TINYINT(1), custom TINYINT(1), language TEXT);
CREATE TABLE tblclients (id INT PRIMARY KEY, email_preferences TEXT, overideduenotices TINYINT(1) NOT NULL);
CREATE TABLE tblcontacts (id INT AUTO_INCREMENT PRIMARY KEY, userid INT, invoiceemails INT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, invoicenum TEXT, date DATE, duedate DATE, total DECIMAL(16,2), status VARCHAR(20), paymentmethod VARCHAR(30));
CREATE TABLE tblemails (id INT AUTO_INCREMENT PRIMARY KEY, userid INT, subject TEXT, message TEXT, date DATETIME NULL, pending TINYINT(1) NOT NULL DEFAULT 0, failed TINYINT(1) NOT NULL DEFAULT 0, retry_count TINYINT(1) NOT NULL DEFAULT 0, campaign_id INT NOT NULL DEFAULT 0, created_at TIMESTAMP NULL);
CREATE TABLE tblactivitylog (id INT AUTO_INCREMENT PRIMARY KEY, date DATETIME, description TEXT, userid INT);

INSERT INTO tblconfiguration VALUES
 ('DisableEmailSending', 'on'), ('SendReminder', ''), ('SendInvoiceReminderDays', '7'),
 ('SendFirstOverdueInvoiceReminder', '0'), ('SendSecondOverdueInvoiceReminder', '5'), ('SendThirdOverdueInvoiceReminder', '0');
INSERT INTO tblemailtemplates (type, name, disabled, custom, language) VALUES
 ('invoice', 'Invoice Created', 1, 0, ''),               -- query 1
 ('invoice', 'Invoice Payment Reminder', 0, 0, ''),      -- enabled: healthy
 ('invoice', 'Invoice Payment Reminder', 1, 0, 'german'),-- one translation only: healthy
 ('invoice', 'First Invoice Overdue Notice', 1, 0, NULL),-- query 1
 ('product', 'Hosting Account Welcome Email', 1, 0, ''); -- not an invoice e-mail: healthy

INSERT INTO tblclients VALUES
 (1, '{"general":"1","invoice":"0","support":"1"}', 0),  -- query 2
 (2, '{"general":1,"invoice":0,"support":1}', 0),        -- off, but a contact gets them: healthy
 (3, '{"general":true,"invoice": false}', 1),            -- both off: query 2
 (4, '{"general":0,"invoice":1,"support":0}', 0),        -- other e-mails off: healthy
 (5, NULL, 0),                                           -- never saved: healthy
 (6, '{"invoice":1}', 1),                                -- overdue notices off: query 2
 (7, '{"invoice":0}', 1),                                -- both off, nothing open: healthy
 (8, '{"invoice":0}', 0),                                -- off, and its contact does not get them: query 2
 (10, '{"invoice":1}', 0), (11, '{"invoice":1}', 0);
INSERT INTO tblcontacts (userid, invoiceemails) VALUES (2, 1), (8, 0);

-- Clients 1 to 8: one e-mail names each invoice, after the due date, so queries 3 and 4 stay quiet about them.
INSERT INTO tblinvoices VALUES
 (101, 1, '', '2025-02-01', '2025-02-15', 10.00, 'Unpaid', 'stripe'),
 (102, 1, '', '2025-01-20', '2025-02-05', 10.00, 'Overdue', 'stripe'),
 (103, 2, '', '2025-02-01', '2025-02-15', 10.00, 'Unpaid', 'stripe'),
 (104, 3, '', '2025-02-01', '2025-02-15', 10.00, 'Payment Pending', 'stripe'),
 (105, 4, '', '2025-02-01', '2025-02-15', 10.00, 'Unpaid', 'stripe'),
 (106, 5, '', '2025-02-01', '2025-02-15', 10.00, 'Unpaid', 'stripe'),
 (107, 6, '', '2025-02-01', '2025-02-16', 10.00, 'Unpaid', 'stripe'),
 (108, 7, '', '2025-02-01', '2025-02-15', 10.00, 'Paid', 'stripe'),
 (109, 7, '', '2025-02-01', '2025-02-15', 0.00, 'Unpaid', 'stripe'),
 (110, 8, '', '2025-02-01', '2025-02-10', 10.00, 'Unpaid', 'stripe');
INSERT INTO tblemails (userid, subject, message, date) SELECT userid, 'Overdue Notice', CONCAT('Invoice #', id, ' is overdue.'), '2025-03-01 09:00:00' FROM tblinvoices;

-- Client 10: query 3, and query 4 for those already overdue.
INSERT INTO tblinvoices VALUES
 (301, 10, '', '2025-03-01', '2099-01-10', 50.00, 'Unpaid', 'paypal'),             -- no e-mail names it: query 3
 (302, 10, NULL, '2025-03-01', '2099-01-10', 50.00, 'Unpaid', 'paypal'),           -- only 3021 and 1302 are named: query 3
 (303, 10, '', '2025-03-01', '2099-01-10', 50.00, 'Unpaid', 'paypal'),             -- named in the link: healthy
 (304, 10, '', '2025-03-01', '2099-01-10', 50.00, 'Unpaid', 'paypal'),             -- named in the subject: healthy
 (305, 10, 'INV-2025/77', '2025-03-01', '2099-01-10', 50.00, 'Unpaid', 'paypal'),  -- named by its number: healthy
 (306, 10, '', '2025-03-10', '2099-01-10', 50.00, 'Unpaid', 'paypal'),             -- named only before it existed: query 3
 (307, 10, '', '2024-12-31', '2099-01-10', 50.00, 'Unpaid', 'paypal'),             -- older than the e-mail log: healthy
 (308, 10, '', CURDATE(), '2099-01-10', 50.00, 'Unpaid', 'paypal'),                -- created today: healthy
 (309, 10, '', CURDATE() - INTERVAL 1 DAY, '2099-01-09', 50.00, 'Unpaid', 'paypal'),-- created yesterday: query 3
 (310, 10, '', '2025-03-01', '2099-01-10', 50.00, 'Draft', 'paypal'),              -- draft: healthy
 (311, 10, '', '2025-03-01', '2099-01-10', 0.00, 'Unpaid', 'paypal'),              -- nothing to pay: healthy
 (312, 10, 'INV-312X', '2025-03-01', '2099-01-10', 50.00, 'Payment Pending', 'paypal'), -- another client was told: query 3
 (313, 10, '', '2025-01-01', '2099-01-11', 50.00, 'Unpaid', 'paypal');             -- same day as the first e-mail in the log: query 3
INSERT INTO tblemails (userid, subject, message, date) VALUES
 (11, 'Welcome', 'Hello', '2025-01-01 08:00:00'),
 (10, 'Invoice 306', 'Same number, an older e-mail', '2025-03-09 09:00:00'),
 (10, 'Customer Invoice', 'Invoice #3021 and #1302', '2025-03-02 09:00:00'),
 (10, 'Customer Invoice', '<a href="https://example.com/viewinvoice.php?id=303">pay</a>', '2025-03-01 00:00:00'),
 (10, 'Invoice 304', NULL, '2025-03-02 09:00:00'),
 (10, 'Customer Invoice', 'Invoice INV-2025/77 is ready', '2025-03-02 09:00:00'),
 (11, 'Customer Invoice', 'Invoice 312 INV-312X', '2025-03-02 09:00:00');

-- Client 11: query 4. The first notice in use goes out 5 days after the due date.
INSERT INTO tblinvoices VALUES
 (401, 11, '', '2025-04-01', CURDATE() - INTERVAL 7 DAY, 80.00, 'Unpaid', 'stripe'),   -- told once, never chased: query 4
 (402, 11, '', '2025-04-01', CURDATE() - INTERVAL 6 DAY, 80.00, 'Unpaid', 'stripe'),   -- the cron may send it today: healthy
 (403, 11, '', '2025-04-01', CURDATE() - INTERVAL 20 DAY, 80.00, 'Unpaid', 'stripe'),  -- chased: healthy
 (404, 11, 'B/9', '2025-04-01', CURDATE() - INTERVAL 20 DAY, 80.00, 'Unpaid', 'stripe'), -- chased by its number: healthy
 (405, 11, '', '2025-04-01', CURDATE() - INTERVAL 20 DAY, 80.00, 'Paid', 'stripe'),    -- paid: healthy
 (406, 11, '', '2025-04-01', CURDATE() - INTERVAL 20 DAY, 0.00, 'Unpaid', 'stripe'),   -- nothing to pay: healthy
 (407, 11, '', '2025-04-01', CURDATE() - INTERVAL 30 DAY, 80.00, 'Overdue', 'stripe'), -- e-mail names 4071 and 1407: query 4
 (408, 6, '', '2025-04-01', CURDATE() - INTERVAL 20 DAY, 80.00, 'Paid', 'stripe'),
 (409, 11, '', '2024-11-01', '2024-12-01', 80.00, 'Unpaid', 'stripe'),                 -- due before the log starts: healthy
 (410, 6, '', '2025-04-01', CURDATE() - INTERVAL 20 DAY, 80.00, 'Unpaid', 'stripe');   -- overdue notices off: query 2, not 4
INSERT INTO tblemails (userid, subject, message, date)
SELECT userid, 'Customer Invoice', CONCAT('Invoice #', id), '2025-04-01 09:00:00' FROM tblinvoices WHERE id BETWEEN 401 AND 410 AND id <> 409;
INSERT INTO tblemails (userid, subject, message, date) VALUES
 (11, 'Invoice 403 is overdue', NULL, CURDATE() - INTERVAL 20 DAY),
 (11, 'Overdue Notice', 'Your invoice B/9', CURDATE() - INTERVAL 10 DAY),
 (11, 'Overdue Notice', 'Invoices #4071 and #1407', CURDATE() - INTERVAL 10 DAY),
 (10, 'Overdue Notice', 'Invoice #401', CURDATE() - INTERVAL 1 DAY);                   -- another client

INSERT INTO tblactivitylog (date, description, userid) VALUES
 ('2025-05-01 09:00:00', 'Email Sending Aborted by Hook (Subject: Customer Invoice)', 1),
 ('2025-05-03 09:00:00', 'Email Sending Aborted by Hook (Subject: Customer Invoice)', 2),
 ('2025-05-04 09:00:00', 'Email Sending Aborted by Hook (Subject: Customer Invoice)', 2),
 ('2025-05-02 09:00:00', 'Email sending aborted by configuration', 0),
 ('2025-05-01 08:00:00', 'Email Sending Failed - Unknown error', 3),
 ('2025-05-01 07:00:00', 'No recipients provided for message', 3),
 ('2025-05-01 06:00:00', 'The following recipients failed: a@example.con', 3),
 ('2025-05-01 05:00:00', 'Message Body Empty', 3),
 ('2025-05-01 04:00:00', 'Could not instantiate mail function.', 3),
 ('2025-05-01 03:00:00', 'SMTP connect() failed.', 3),
 ('2025-05-01 02:00:00', 'SMTP Error: Could not connect to SMTP host.', 3),
 ('2025-05-01 01:00:00', 'SMTP Error: Could not authenticate.', 3),
 ('2025-05-01 00:30:00', 'Sender verify failed', 3),
 ('2025-05-05 09:00:00', 'Email Sent to Ana (Customer Invoice) - Client ID: 1', 1),                       -- sent: healthy
 ('2025-05-05 09:00:00', 'Email Sent to Ana ([Ticket ID: 1] SMTP connect() failed) - Client ID: 1', 1),   -- a ticket about SMTP: healthy
 ('2025-05-05 09:00:00', 'Automated Task: Starting Invoice & Overdue Reminders', 0);                      -- healthy

INSERT INTO tblemails (userid, subject, message, date, pending, failed, retry_count, campaign_id, created_at) VALUES
 (1, 'Holiday hours', 'x', NULL, 0, 1, 3, 7, '2025-06-01 13:00:00'),
 (2, 'Holiday hours', 'x', NULL, 0, 1, 2, 7, '2025-06-01 13:00:05'),
 (2, 'Holiday hours', 'x', NULL, 1, 0, 0, 7, '2025-06-01 13:00:09'),
 (3, 'Holiday hours', 'x', '2025-06-01 13:05:00', 0, 0, 0, 7, '2025-06-01 13:00:09'),  -- delivered: healthy
 (4, 'New prices', 'x', NULL, 1, 0, 0, 8, '2025-06-02 10:00:00'),
 (5, 'Queued just now', 'x', NULL, 1, 0, 0, 9, NOW());                                  -- still in the queue: healthy
