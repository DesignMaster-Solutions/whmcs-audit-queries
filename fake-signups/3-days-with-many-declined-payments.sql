-- Days with five or more declined payments on one gateway: card testing shows up as a burst of declines.
-- The result text depends on the gateway: check Billing > Gateway Log for the words yours uses and add them to the list.
-- Read only. Run on a copy of the database.
SELECT DATE(date) AS day, gateway, COUNT(*) AS declined
FROM tblgatewaylog
WHERE result IN ('Declined', 'Failed')
GROUP BY day, gateway
HAVING COUNT(*) >= 5
ORDER BY day DESC, gateway;
