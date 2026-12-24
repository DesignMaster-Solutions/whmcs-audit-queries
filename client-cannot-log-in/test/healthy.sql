UPDATE tblusers SET password = 'x' WHERE password = '';
DELETE FROM tblusers_clients;
DELETE FROM tblusers;
INSERT INTO tblusers (id, email, password, last_ip) SELECT id, TRIM(email), 'x', '198.51.100.1' FROM tblclients;
INSERT INTO tblusers_clients (auth_user_id, client_id, owner) SELECT id, id, 1 FROM tblclients;
UPDATE tblcontacts SET subaccount = 0;
UPDATE tbluser_invites SET accepted_at = created_at;
DELETE FROM tblbannedips WHERE ip = '*';
