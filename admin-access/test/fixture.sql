-- Synthetic data. Only the columns the queries read. IP addresses are from the documentation ranges, dates count back from today.
CREATE TABLE tbladminroles (id INT PRIMARY KEY, name TEXT);
CREATE TABLE tbladmins (id INT PRIMARY KEY, roleid INT, username VARCHAR(50), authmodule VARCHAR(30) DEFAULT '', disabled INT DEFAULT 0, created_at DATETIME);
CREATE TABLE tbldeviceauth (id INT PRIMARY KEY, user_id INT, is_admin INT DEFAULT 1, description VARCHAR(80), last_access DATETIME, created_at DATETIME, deleted_at DATETIME);
CREATE TABLE tbladminlog (id INT PRIMARY KEY AUTO_INCREMENT, adminusername VARCHAR(50), logintime DATETIME, ipaddress VARCHAR(45));
CREATE TABLE tblactivitylog (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME, description TEXT);

INSERT INTO tbladminroles VALUES (1, 'Full Administrator'), (2, 'Support Operator');
INSERT INTO tbladmins VALUES
 (1, 1, 'owner', 'totp', 0, '1001-01-01'),                          -- healthy: second factor, logs in, no usable creation date
 (2, 2, 'support', '', 0, '2020-01-01'),                            -- query 1
 (3, 1, 'contractor', 'totp', 0, '2021-01-01'),                     -- query 2: last login 91 days ago
 (4, 9, 'never', 'duosecurity', 0, CURDATE() - INTERVAL 91 DAY),    -- query 2: no login, role deleted
 (5, 1, 'left', '', 1, '2020-01-01'),                               -- healthy: disabled
 (6, 1, 'helper', 'totp', 0, CURDATE() - INTERVAL 90 DAY),          -- query 4, and too new for query 2
 (7, 2, 'gone', '', 1, CURDATE() - INTERVAL 10 DAY),                -- query 4: created and already disabled
 (8, 2, 'edge', 'totp', 0, '2020-01-01'),                           -- healthy: last login exactly 90 days ago
 (9, 9, 'setup', '', 0, '2020-01-01'),                              -- queries 1 and 2: no login, role deleted
 (10, 9, 'invited', 'totp', 0, CURDATE() - INTERVAL 90 DAY),        -- query 4: no login yet, too new for query 2
 (11, 2, 'back', 'totp', 0, '2020-01-01');                          -- healthy: first login exactly 30 days ago, all networks new

INSERT INTO tbldeviceauth VALUES
 (1, 1, 1, 'old app', CURDATE() - INTERVAL 91 DAY, '2022-01-01', NULL),          -- query 3
 (2, 1, 1, 'forgotten', '1001-01-01', CURDATE() - INTERVAL 91 DAY, NULL),        -- query 3: never used
 (3, 1, 1, 'in use', CURDATE() - INTERVAL 90 DAY, '2022-01-01', NULL),           -- healthy
 (4, 1, 1, 'removed', '1001-01-01', '2022-01-01', '2023-01-01'),                 -- healthy: deleted
 (5, 5, 1, 'of a disabled admin', '1001-01-01', '2022-01-01', NULL),             -- healthy: stops with the admin
 (6, 99, 1, 'of a deleted admin', '1001-01-01', '2022-01-01', NULL),             -- healthy: same
 (7, 1, 0, 'not an admin key', '1001-01-01', '2022-01-01', NULL),                -- healthy
 (8, 1, 1, 'new app', '1001-01-01', CURDATE() - INTERVAL 90 DAY, NULL),          -- query 4, and too new for query 3
 (9, 99, 1, 'made and removed', CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 4 DAY),  -- query 4
 (10, 1, 0, 'not an admin key', '1001-01-01', CURDATE() - INTERVAL 5 DAY, NULL); -- healthy

INSERT INTO tbladminlog (adminusername, logintime, ipaddress) VALUES
 ('owner', '2024-01-01', '192.0.2.1'), ('owner', '2024-01-02', '2001:db8:1::1'),
 ('owner', CURDATE() - INTERVAL 3 DAY, '192.0.2.77'),          -- healthy: same network, other address
 ('owner', CURDATE() - INTERVAL 3 DAY, '2001:db8:2::9'),       -- healthy: same, IPv6
 ('owner', CURDATE() - INTERVAL 30 DAY, '203.0.113.5'), ('owner', CURDATE() - INTERVAL 2 DAY, '203.0.113.9'), ('owner', CURDATE() - INTERVAL 1 DAY, '203.0.113.9'),  -- query 6
 ('support', '2024-01-01', '198.51.100.1'), ('support', CURDATE() - INTERVAL 31 DAY, '203.0.113.6'),  -- healthy: new network 31 days ago
 ('support', CURDATE() - INTERVAL 1 DAY, '3fff:1:1::5'),    -- query 6, IPv6
 ('contractor', '2023-01-01', '192.0.2.8'), ('contractor', CURDATE() - INTERVAL 91 DAY, '192.0.2.8'),
 ('edge', CURDATE() - INTERVAL 90 DAY, '192.0.2.9'),
 ('left', '2021-01-01', '192.0.2.10'),
 ('back', CURDATE() - INTERVAL 30 DAY, '192.0.2.12'), ('back', CURDATE() - INTERVAL 9 DAY, '198.51.100.12'),
 ('helper', CURDATE() - INTERVAL 20 DAY, '198.51.100.30'), ('helper', CURDATE() - INTERVAL 10 DAY, '203.0.113.30'),  -- healthy: everything is new for a new admin
 ('ghost', CURDATE() - INTERVAL 60 DAY, '198.51.100.66'), ('ghost', CURDATE() - INTERVAL 59 DAY, '198.51.100.67'), ('ghost', CURDATE() - INTERVAL 59 DAY, '198.51.100.67'),  -- query 5
 ('renamed', '2023-05-05', '192.0.2.11'), ('shared', '2022-01-01', '192.0.2.13'), ('shared', CURDATE() - INTERVAL 40 DAY, '192.0.2.13');                      -- query 5

INSERT INTO tblactivitylog (date, description) VALUES
 (CURDATE() - INTERVAL 90 DAY, 'Failed Admin Login Attempt - IP: 203.0.113.9'), (CURDATE() - INTERVAL 40 DAY, 'Failed Admin Login Attempt - IP: 203.0.113.9'), (CURDATE() - INTERVAL 2 DAY, 'Failed Admin Login Attempt - IP: 203.0.113.9'),  -- query 7, then owner got in
 (CURDATE() - INTERVAL 5 DAY, 'Failed Admin Login Attempt - IP: 198.51.100.200'), (CURDATE() - INTERVAL 5 DAY, 'Failed Admin Login Attempt - IP: 198.51.100.200'), (CURDATE() - INTERVAL 4 DAY, 'Failed Admin Login Attempt - IP: 198.51.100.200'), (CURDATE() - INTERVAL 4 DAY, 'Failed Admin Login Attempt - IP: 198.51.100.200'),  -- query 7, nobody got in
 (CURDATE() - INTERVAL 9 DAY, 'Failed Admin Login Attempt - IP: 192.0.2.10'), (CURDATE() - INTERVAL 9 DAY, 'Failed Admin Login Attempt - IP: 192.0.2.10'), (CURDATE() - INTERVAL 8 DAY, 'Failed Admin Login Attempt - IP: 192.0.2.10'),  -- query 7: the login from this IP came years before
 (CURDATE() - INTERVAL 5 DAY, 'Failed Admin Login Attempt - IP: 192.0.2.77'), (CURDATE() - INTERVAL 4 DAY, 'Failed Admin Login Attempt - IP: 192.0.2.77'),  -- healthy: a typo, twice
 (CURDATE() - INTERVAL 91 DAY, 'Failed Admin Login Attempt - IP: 192.0.2.50'), (CURDATE() - INTERVAL 5 DAY, 'Failed Admin Login Attempt - IP: 192.0.2.50'), (CURDATE() - INTERVAL 5 DAY, 'Failed Admin Login Attempt - IP: 192.0.2.50'),  -- healthy: only two in the window
 (CURDATE() - INTERVAL 5 DAY, 'Failed Login Attempt - IP: 192.0.2.60'), (CURDATE() - INTERVAL 5 DAY, 'Failed Login Attempt - IP: 192.0.2.60'), (CURDATE() - INTERVAL 5 DAY, 'Failed Login Attempt - IP: 192.0.2.60');  -- healthy: other log line
