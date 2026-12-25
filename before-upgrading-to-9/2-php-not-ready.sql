-- The PHP version the WHMCS cron last ran on, when it is not one the update accepts:
-- WHMCS 9 needs PHP 8.2 or newer, and PHP 8.4 only works from WHMCS 9.1 on, so WHMCS goes first.
-- The website can be on another PHP version: compare with Utilities > System > PHP Info.
-- Read only. Run on a copy of the database.
SELECT p.php AS cron_php, p.version AS installed_version,
       CASE WHEN p.php_branch < 8002 THEN 'too old for WHMCS 9' ELSE 'too new before WHMCS 9.1' END AS problem
FROM (
  SELECT c.value AS php, v.value AS version,
         SUBSTRING_INDEX(c.value, '.', 1) * 1000 + SUBSTRING_INDEX(SUBSTRING_INDEX(c.value, '.', 2), '.', -1) AS php_branch,
         SUBSTRING_INDEX(v.value, '.', 1) * 1000 + SUBSTRING_INDEX(SUBSTRING_INDEX(v.value, '.', 2), '.', -1) AS branch
  FROM tblconfiguration c JOIN tblconfiguration v ON v.setting = 'Version'
  WHERE c.setting = 'CronPHPVersion' AND c.value <> ''
) p
WHERE p.php_branch < 8002 OR (p.php_branch >= 8004 AND p.branch < 9001)
ORDER BY p.branch, p.php_branch;
