-- Synthetic data only: the few WHMCS columns these queries read.
SET SESSION sql_mode = ''; -- WHMCS stores an empty date as 0000-00-00, which strict mode refuses to insert
CREATE TABLE tblservers (id INT PRIMARY KEY, name TEXT, type TEXT, maxaccounts INT, active INT, disabled INT);
CREATE TABLE tblservergroups (id INT PRIMARY KEY, name TEXT);
CREATE TABLE tblservergroupsrel (id INT AUTO_INCREMENT PRIMARY KEY, groupid INT, serverid INT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, name TEXT, servertype TEXT, servergroup INT, autosetup TEXT, hidden INT, retired INT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, server INT, domainstatus VARCHAR(20), regdate DATE, nextduedate DATE, domain TEXT, username TEXT);

INSERT INTO tblservers VALUES
 (1, 'web1', 'cpanel', 4, 1, 0),      -- full, web2 has room
 (2, 'web2', 'cpanel', 0, 0, 0),      -- no maximum set
 (3, 'old1', 'cpanel', 1, 0, 1),      -- disabled, still in use (and over its maximum: query 5 skips it)
 (4, 'plesk1', 'plesk', 1, 0, 0),     -- over its maximum, not the default, no other Plesk server
 (5, 'old2', 'cpanel', 0, 0, 1),      -- disabled, only closed services
 (6, 'da1', 'directadmin', 9, 1, 1),  -- the default, but disabled
 (7, 'old3', 'plesk', 0, 0, 1);       -- disabled, only free services
INSERT INTO tblservergroups VALUES (1, 'Shared'), (2, 'Retired boxes'), (3, 'Empty'), (4, 'Plesk only');
INSERT INTO tblservergroupsrel (groupid, serverid) VALUES (1, 1), (1, 3), (2, 3), (2, 5), (4, 4);
INSERT INTO tblproducts VALUES
 (1, 'Shared Hosting', 'cpanel', 1, 'payment', 0, 0),
 (2, 'Reseller', 'cpanel', 0, 'payment', 0, 0),        -- no group, web1 is the default
 (3, 'Plesk Hosting', 'plesk', 0, 'on', 1, 0),         -- query 4: no default Plesk server
 (4, 'Plesk Business', 'plesk', 4, 'on', 0, 0),        -- the group has one
 (5, 'Legacy Plan', 'cpanel', 2, 'payment', 0, 0),     -- query 4: only disabled servers in the group
 (6, 'Promo Plan', 'cpanel', 3, 'payment', 0, 0),      -- query 4: empty group
 (7, 'Partner Plan', 'cpanel', 9, '', 1, 0),           -- query 4: group deleted
 (8, 'Moved Plan', 'cpanel', 4, 'payment', 0, 0),      -- query 4: the group only has Plesk
 (9, 'Closed Plan', 'cpanel', 9, 'payment', 0, 1),     -- retired
 (10, 'Software License', 'licensing', 0, 'payment', 0, 0), -- module that uses no server
 (11, 'Consulting', '', 0, '', 0, 0),                  -- no module
 (12, 'DirectAdmin Hosting', 'directadmin', 0, 'on', 0, 0), -- query 4: the default is disabled
 (13, 'Game Server', 'tcadmin', 8, 'on', 0, 0),        -- query 4: group deleted and no server of the module left
 (14, 'Old Consulting', '', 9, '', 0, 0);              -- no module, group left behind
INSERT INTO tblhosting VALUES
 -- query 1
 (101, 1, 1, 0, 'Active', '2026-11-09', '2027-01-09', 'lost-server.example', 'lostserv'),
 (102, 2, 1, 88, 'Suspended', '2024-02-01', '2027-02-01', 'server-deleted.example', 'serverde'),
 (103, 3, 13, 77, 'Active', '2023-05-01', '2027-05-01', 'game.example', 'game1'),
 (104, 3, 1, 0, 'Active', '2022-01-01', '2027-01-01', 'also-never-created.example', ''),
 (105, 4, 1, 0, 'Pending', '2026-12-20', '2026-12-20', 'pending.example', ''),
 (106, 4, 1, 0, 'Terminated', '2020-01-01', '2021-01-01', 'gone.example', 'gone'),
 (107, 5, 10, 0, 'Active', '2026-01-01', '2027-01-01', '', ''),
 (108, 5, 11, 0, 'Active', '2026-01-01', '2027-01-01', '', ''),
 (109, 5, 11, 66, 'Active', '2026-01-01', '2027-01-01', '', ''),
 -- query 2
 (202, 6, 1, 4, 'Active', '2025-01-01', '2027-01-01', 'cpanel-on-plesk.example', 'onplesk'),
 (201, 6, 4, 2, 'Suspended', '2025-01-01', '2027-01-01', 'plesk-on-cpanel.example', 'oncpanel'),
 (203, 6, 1, 4, 'Cancelled', '2025-01-01', '2026-01-01', 'closed.example', 'closed'),
 (204, 6, 11, 2, 'Active', '2025-01-01', '2027-01-01', 'manual.example', 'manual'),
 (205, 6, 4, 4, 'Active', '2025-01-01', '2027-01-01', 'right-server.example', 'right'),
 -- query 3
 (301, 7, 1, 3, 'Active', '2025-01-01', '2027-03-01', 'still-here.example', 'still'),
 (302, 7, 1, 3, 'Suspended', '2025-01-01', '2027-02-01', 'still-too.example', 'stilltoo'),
 (303, 7, 1, 3, 'Active', '2025-01-01', '0000-00-00', 'free.example', 'free'),
 (304, 7, 1, 3, 'Terminated', '2025-01-01', '2026-02-01', 'left.example', 'left'),
 (305, 7, 1, 5, 'Terminated', '2025-01-01', '2026-02-01', 'left-too.example', 'lefttoo'),
 (306, 7, 4, 7, 'Active', '2025-01-01', '0000-00-00', 'free-plesk-1.example', 'freepl1'),
 (307, 7, 4, 7, 'Active', '2025-01-01', '0000-00-00', 'free-plesk-2.example', 'freepl2'),
 (308, 7, 4, 7, 'Active', '2025-01-01', '0000-00-00', 'free-plesk-3.example', 'freepl3'),
 (309, 7, 4, 7, 'Active', '2025-01-01', '0000-00-00', 'free-plesk-4.example', 'freepl4'),
 -- query 5 and 6: web1 has exactly four live services
 (601, 8, 1, 1, 'Active', '2025-01-01', '2027-01-01', 'first.example', 'shared'),
 (602, 9, 1, 1, 'Suspended', '2026-01-01', '2027-01-01', 'second.example', 'shared'),
 (603, 8, 2, 1, 'Active', '2025-01-01', '2027-01-01', 'mine.example', 'imported'),
 (604, 8, 1, 1, 'Active', '2026-01-01', '2027-01-01', 'mine.example', 'imported'),
 (605, 8, 1, 1, 'Terminated', '2024-01-01', '2025-01-01', 'mine.example', 'imported'),
 (606, 9, 1, 2, 'Active', '2025-01-01', '2027-01-01', 'other-server.example', 'shared'),
 (607, 9, 1, 2, 'Active', '2025-01-01', '2027-01-01', 'no-user-1.example', ''),
 (608, 9, 1, 2, 'Active', '2025-01-01', '2027-01-01', 'no-user-2.example', ''),
 (609, 9, 11, 2, 'Active', '2025-01-01', '2027-01-01', 'by-hand.example', 'shared'),
 (611, 9, 10, 0, 'Active', '2025-01-01', '2027-01-01', '', 'license'), -- same username, but on no server
 (612, 9, 10, 0, 'Active', '2025-01-01', '2027-01-01', '', 'license'),
 (610, 9, 1, 2, 'Terminated', '2025-01-01', '2026-01-01', 'other-server.example', 'shared');
