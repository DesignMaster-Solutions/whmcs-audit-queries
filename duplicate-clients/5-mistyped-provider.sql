-- Accounts whose e-mail provider is mistyped (gmial.com, hotmail.con...). They never match the other queries and get
-- no invoice e-mail either. Search the part before the @ to find the client's other account. Read only.
SELECT id, email, status
FROM tblclients
WHERE SUBSTRING_INDEX(LOWER(TRIM(email)), '@', -1) IN
  ('gmial.com', 'gmai.com', 'gamil.com', 'gmail.co', 'gmail.con', 'hotmial.com', 'hotmail.co',
   'hotmail.con', 'outlok.com', 'outlook.con', 'yaho.com', 'yahoo.con', 'icloud.con')
ORDER BY id;
