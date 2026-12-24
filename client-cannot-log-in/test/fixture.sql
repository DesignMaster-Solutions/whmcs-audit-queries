-- Synthetic data. Only the columns the queries read. Each row has one job, named in the comment.
CREATE TABLE tblclients (id INT PRIMARY KEY, email TEXT, status VARCHAR(10));
CREATE TABLE tblusers (id INT PRIMARY KEY, email VARCHAR(255), password VARCHAR(255), last_ip VARCHAR(64), last_login TIMESTAMP NULL, created_at TIMESTAMP NULL);
CREATE TABLE tblusers_clients (id INT PRIMARY KEY AUTO_INCREMENT, auth_user_id INT, client_id INT, owner TINYINT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domainstatus VARCHAR(20));
CREATE TABLE tblcontacts (id INT PRIMARY KEY, userid INT, email TEXT, subaccount INT);
CREATE TABLE tbluser_invites (id INT PRIMARY KEY, email VARCHAR(255), client_id INT, accepted_at TIMESTAMP NULL, created_at TIMESTAMP NULL, deleted_at TIMESTAMP NULL);
CREATE TABLE tblbannedips (id INT PRIMARY KEY, ip TEXT, reason TEXT, expires DATETIME);

-- Query 1
INSERT INTO tblclients VALUES
 (1, 'new@one.example', 'Active'),            -- the profile was changed, the login was not
 (2, 'taken@two.example', 'Inactive'),        -- user 20 already logs in with the profile address
 (3, ' SAME@three.example ', 'Active'),       -- no: only case and spaces differ
 (4, 'new@four.example', 'Closed'),           -- no: closed
 (5, 'boss@five.example', 'Active'),          -- no: the owner matches, the helper is somebody else
 (6, 'new@six.example', 'Active');            -- more active services than client 1
INSERT INTO tblusers VALUES
 (10, 'old@one.example', 'x', '', '2026-03-01 10:00:00', NULL),
 (11, 'old@two.example', 'x', '', NULL, NULL),
 (12, 'same@three.example', 'x', '', NULL, NULL),
 (13, 'old@four.example', 'x', '', NULL, NULL),
 (14, 'boss@five.example', 'x', '', NULL, NULL),
 (15, 'helper@five.example', 'x', '', NULL, NULL),
 (16, 'old@six.example', 'x', '', NULL, NULL),
 (20, 'taken@two.example', 'x', '', NULL, NULL);
INSERT INTO tblusers_clients (auth_user_id, client_id, owner) VALUES
 (10, 1, 1), (11, 2, 1), (12, 3, 1), (13, 4, 1), (14, 5, 1), (15, 5, 0), (16, 6, 1),
 (20, 5, 0);                                  -- user 20 helps on client 5, so query 4 leaves it alone
INSERT INTO tblhosting VALUES (1, 6, 'Active'), (2, 6, 'Active'), (3, 1, 'Active'), (4, 1, 'Terminated'), (5, 1, 'Suspended');

-- Query 2
INSERT INTO tblclients VALUES
 (30, 'a@thirty.example', 'Active'),          -- nobody is linked
 (31, 'a@thirtyone.example', 'Active'),       -- the owner's login was deleted, a helper is left
 (32, 'a@thirtytwo.example', 'Inactive'),     -- a helper, no owner
 (33, 'a@thirtythree.example', 'Closed');     -- no: closed
INSERT INTO tblusers_clients (auth_user_id, client_id, owner) VALUES (999, 31, 1), (15, 31, 0), (15, 32, 0), (14, 32, 0);
INSERT INTO tblhosting VALUES (6, 32, 'Active'), (7, 32, 'Cancelled');

-- Query 3
INSERT INTO tblclients VALUES (40, 'a@forty.example', 'Active'), (41, 'a@fortyone.example', 'Closed');
INSERT INTO tblusers VALUES
 (40, 'a@forty.example', '', '', NULL, '2026-01-05 08:00:00'),   -- owner with no password
 (39, 'help@forty.example', '', '', NULL, '2026-01-06 08:00:00'), -- helper with no password, listed after the owner
 (41, 'a@fortyone.example', '', '', NULL, NULL);                 -- no: the only account is closed
INSERT INTO tblusers_clients (auth_user_id, client_id, owner) VALUES (40, 40, 1), (39, 40, 0), (41, 41, 1);

-- Query 4
INSERT INTO tblclients VALUES (50, ' a@fifty.example', 'Active'), (51, 'a@fiftyone.example', 'Closed');
INSERT INTO tblusers VALUES
 (50, 'a@fifty.example', 'x', '', '2026-05-01 09:00:00', NULL),  -- profile address, linked only to a deleted client
 (51, 'owner@fifty.example', 'x', '', NULL, NULL),
 (52, 'books@fifty.example', 'x', '', NULL, NULL),               -- contact address, linked to nothing
 (53, 'a@fiftyone.example', 'x', '', NULL, NULL),                -- no: that client is closed
 (54, 'nobody@else.example', 'x', '', NULL, NULL),               -- no: the address is on no client
 (55, 'books@fiftyone.example', 'x', '', NULL, NULL);            -- no: contact of a closed client
INSERT INTO tblusers_clients (auth_user_id, client_id, owner) VALUES (50, 9999, 1), (51, 50, 1);
INSERT INTO tblcontacts VALUES
 (1, 50, ' books@fifty.example', 0),
 (2, 50, '  a@fifty.example', 0),                                -- same as the profile: listed once
 (4, 50, ' books@fifty.example ', 0),                             -- contact 1 again: listed once
 (3, 51, 'books@fiftyone.example', 0);

-- Query 5
INSERT INTO tblcontacts VALUES
 (10, 5, 'tech@five.example', 1),             -- had a login, has none now
 (11, 5, 'old@one.example', 1),               -- logs in, but only to client 1
 (12, 5, 'helper@five.example ', 1),          -- no: linked to this client
 (13, 5, 'plain@five.example', 0),            -- no: never had a login
 (14, 4, 'tech@four.example', 1);             -- no: closed client

-- Query 6
INSERT INTO tbluser_invites VALUES
 (1, 'late@five.example', 5, NULL, NOW() - INTERVAL 30 DAY, NULL),
 (2, 'late@five.example', 5, NULL, NOW() - INTERVAL 8 DAY, NULL),                -- invited twice, both expired
 (3, 'fresh@five.example', 5, NULL, NOW() - INTERVAL 30 DAY, NULL),              -- no: invited again 6 days ago
 (4, 'fresh@five.example', 5, NULL, NOW() - INTERVAL 6 DAY, NULL),
 (5, 'used@five.example', 5, NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 30 DAY, NULL), -- no: accepted with another address
 (6, 'gone@five.example', 5, NULL, NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 20 DAY), -- no: cancelled
 (7, 'helper@five.example', 5, NULL, NOW() - INTERVAL 30 DAY, NULL),             -- no: already linked to this client
 (8, 'late@four.example', 4, NULL, NOW() - INTERVAL 30 DAY, NULL),               -- no: closed client
 (9, 'old@one.example', 5, NULL, NOW() - INTERVAL 40 DAY, NULL);                 -- has a login, only on client 1

-- Query 7
INSERT INTO tblclients VALUES (70, 'a@seventy.example', 'Active'), (71, 'a@seventyone.example', 'Closed');
INSERT INTO tblusers VALUES
 (70, 'a@seventy.example', 'x', '203.0.113.7', '2026-06-01 09:00:00', NULL),
 (71, 'a@seventyone.example', 'x', '203.0.113.7', NULL, NULL);                   -- no: closed client
INSERT INTO tblusers_clients (auth_user_id, client_id, owner) VALUES (70, 70, 1), (71, 71, 1);
INSERT INTO tblbannedips VALUES
 (1, '203.0.113.7', 'Failed logins', '2099-01-02 00:00:00'),
 (2, '203.0.*.*', 'Range', '2099-01-01 00:00:00'),
 (3, '203.0.113.7', 'Expired', '2020-01-01 00:00:00'),                           -- no: over
 (4, '203.0.113.70', 'Other address', '2099-01-01 00:00:00'),                    -- no
 (5, '*', 'Everything', '2099-01-03 00:00:00');                                  -- users with no address yet are not listed
