-- Debug logging that is switched on. WHMCS says to turn each one off when you are not chasing a problem.
-- last_changed = when the setting was last saved (0000-00-00 on very old installs). Read only.
SELECT setting, value, updated_at AS last_changed,
  CASE setting WHEN 'ModuleDebugMode' THEN 'System Logs > Module Log' ELSE 'General Settings > Other' END AS where_to_turn_off
FROM tblconfiguration
WHERE setting IN ('ModuleDebugMode', 'LogErrors', 'SQLErrorReporting', 'DisplayErrors', 'HooksDebugMode')
  AND value NOT IN ('', '0', 'off')
ORDER BY setting;
