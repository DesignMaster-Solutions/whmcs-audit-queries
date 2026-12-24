-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblclients (id INT PRIMARY KEY, email VARCHAR(100), status VARCHAR(20));
CREATE TABLE tblcontacts (id INT PRIMARY KEY, userid INT, email VARCHAR(100));
CREATE TABLE tblusers (id INT PRIMARY KEY, email VARCHAR(100));
CREATE TABLE tblusers_clients (auth_user_id INT, client_id INT);
CREATE TABLE tbladmins (id INT PRIMARY KEY, username VARCHAR(50), email VARCHAR(100), disabled INT);
CREATE TABLE tblactivitylog (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME);
CREATE TABLE tbltickets (id INT PRIMARY KEY, tid VARCHAR(20), userid INT, title VARCHAR(100), status VARCHAR(20), lastreply DATETIME);
CREATE TABLE tblticketmaillog (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME, email TEXT, status TEXT);
CREATE TABLE tblticketpendingimports (ticket_id INT, ticketmaillog_id INT);
CREATE TABLE tblticketspamfilters (id INT PRIMARY KEY, type VARCHAR(10), content TEXT);
CREATE TABLE tblticketdepartments (id INT PRIMARY KEY, name TEXT, email TEXT, host TEXT, login TEXT);

INSERT INTO tblclients VALUES
 (1, 'ana@one.example', 'Active'), (2, 'office@two.example', 'Active'), (3, 'cara@three.example', 'Active'),
 (4, 'shop@four.example', 'Closed'), (5, 'gone@five.example', 'Closed'), (6, '', 'Active');  -- a client with no e-mail
INSERT INTO tblcontacts VALUES (1, 2, 'ben@two.example');
INSERT INTO tblusers VALUES (1, 'ana@one.example'), (2, 'cara@three.example'), (3, 'login@one.example');
INSERT INTO tblusers_clients VALUES (1, 1), (2, 3), (2, 4), (3, 1);  -- Cara also logs in to closed account 4

INSERT INTO tblticketmaillog (id, date, email, status) VALUES
 (1,  '2026-05-01 09:00:00', 'ana@one.example',      'senderNotAuthorized'),            -- held back from ticket 1
 (2,  '2026-05-03 09:00:00', 'Ana@One.example',      'senderNotAuthorized'),            -- same person, other capitals
 (3,  '2026-05-04 09:00:00', 'ana@one.example',      'blockedEmailLoop'),
 (4,  '2026-05-04 10:00:00', 'new@lead.example',     'unregisteredEmailAddress'),       -- not a client: query 1 only
 (5,  '2026-05-05 10:00:00', 'new@lead.example',     'unregisteredEmailAddress'),
 (6,  '2026-05-05 11:00:00', 'ben@two.example',      'deptNotFound'),                   -- a contact
 (7,  '2026-05-06 09:00:00', 'cara@three.example',   'Only Replies Allowed by Email'),  -- old text, login on two accounts
 (8,  '2026-05-06 10:00:00', 'ana@one.example',      'autoResponder'),                  -- out of office: query 1 only
 (9,  '2026-05-06 11:00:00', 'ben@two.example',      'rejectedByOperator'),             -- staff decided: query 1 only
 (10, '2026-05-07 09:00:00', 'ana@one.example',      'successfulNew'),
 (11, '2026-05-07 10:00:00', 'ana@one.example',      'Ticket Imported Successfully'),
 (12, '2026-02-09 10:00:00', 'login@one.example',    'spamPhrase'),                     -- exactly 90 days: listed; only a login has it
 (13, '2026-02-09 09:59:59', 'ana@one.example',      'spamSender'),                     -- one second older: not listed
 (14, '2026-05-07 11:00:00', '',                     'missingSender'),                  -- must not match the client with no e-mail
 (15, '2026-05-08 09:00:00', 'ben@two.example',      'senderNotAuthorized'),            -- held back from ticket 2, answered since
 (16, '2026-05-08 10:00:00', 'ben@two.example',      'successfulReply'),                -- held back, then imported
 (17, '2026-05-08 11:00:00', 'new@lead.example',     'senderNotAuthorized'),            -- its ticket was deleted
 (18, '2026-05-08 12:00:00', 'cara@three.example',   'senderNotAuthorized'),            -- held back from ticket 4, same second as its last reply
 (19, '2026-04-10 09:59:59', 'ok@six.example',       'successfulNew'),                  -- one second before the last 30 days
 (20, '2026-04-10 10:00:00', 'ok@six.example',       'successfulNew'),                  -- exactly 30 days: counted
 (21, '2026-05-10 10:00:00', 'ok@six.example',       'successfulNew');                  -- the last e-mail WHMCS ever imported
-- Twelve more normal ones, so the last 30 days hold exactly 30.
INSERT INTO tblticketmaillog (date, email, status)
SELECT '2026-05-09 08:00:00', 'ok@six.example', 'successfulReply' FROM tblticketmaillog WHERE id BETWEEN 1 AND 12;
INSERT INTO tblactivitylog (date) VALUES ('2026-05-01 00:00:00'), ('2026-05-17 10:00:01');  -- 7 days and one second later

INSERT INTO tbltickets VALUES
 (1, 'AAA-111', 1, 'Site down',      'Answered',       '2026-05-02 09:00:00'),
 (2, 'BBB-222', 2, 'Invoice copy',   'Answered',       '2026-05-08 09:30:00'),
 (3, 'CCC-333', 2, 'New mailbox',    'Customer-Reply', '2026-05-08 10:00:00'),
 (4, 'DDD-444', 3, 'Domain renewal', 'Closed',         '2026-05-08 12:00:00');
INSERT INTO tblticketpendingimports VALUES (1, 1), (1, 2), (2, 15), (3, 16), (99, 17), (4, 18);

INSERT INTO tblticketspamfilters VALUES
 (1, 'sender',  'ana@one.example'), (2, 'sender', ' ben@two.example '), (3, 'sender', 'cara@three.example'),
 (4, 'sender',  'gone@five.example'),    -- closed account
 (5, 'subject', 'ana@one.example'),      -- not a sender filter
 (6, 'sender',  ''),                     -- must not match the client with no e-mail
 (7, 'sender',  'spam@bad.example'), (8, 'sender', 'login@one.example');

INSERT INTO tblticketdepartments VALUES
 (1, 'Support', 'support@host.example', 'mail.host.example',  'inbox@host.example'),
 (2, 'Sales',   'sales@host.example',   'mail.host.example',  'inbox@host.example'),   -- same mailbox as Support
 (3, 'Billing', 'support@host.example', '',                   ''),                     -- same address as Support
 (4, 'Abuse',   'abuse@host.example',   'mail2.host.example', 'inbox@host.example'),   -- same login on another server
 (5, 'Legacy',  '',                     '',                   ''),
 (6, 'Old',     '',                     '',                   ''),                     -- two empty ones: nothing shared
 (7, 'Draft',   'draft@host.example',   'mail.host.example',  ''),
 (8, 'Draft 2', 'draft2@host.example',  'mail.host.example',  ''),                     -- server filled in, no login yet
 (9, 'Piped',   'piped@host.example',   '',                   'left@host.example'),
 (10, 'Piped 2', 'piped2@host.example', '',                   'left@host.example'), -- login left over, no server: piping
 (11, 'VIP',    'support@host.example', 'mail2.host.example', 'inbox2@host.example'),  -- same address, another mailbox
 (12, 'Night',  'support@host.example', 'mail3.host.example', 'inbox@host.example'),   -- same address and login, another server
 (13, 'Day',    'support@host.example', 'mail.host.example',  'day@host.example'),     -- same address and server, another login
 (14, 'Fax',    'fax@host.example',     '',                   'left@host.example'),
 (15, 'Fax 2',  'fax@host.example',     '',                   'left@host.example');    -- same address, no server: no mailbox to share

INSERT INTO tbladmins VALUES
 (1, 'ana',   'ana@one.example', 0), (2, 'ben', 'ben@two.example', 1),     -- disabled
 (3, 'robot', '', 0), (4, 'dave', 'dave@host.example', 0),
 (5, 'erin',  'gone@five.example', 0),                                     -- only a closed account
 (6, 'cara',  'cara@three.example', 0), (7, 'lo', 'login@one.example', 0),
 (8, 'benny', 'ben@two.example', 0);                                       -- a contact
