-- PayPal Basic or PayPal Checkout is active and the move to PayPal Payments is not set up: new orders can still pick the old module,
-- or PayPal Payments (paypal_ppcpv) is off, so WHMCS has nothing to move the clients to.
-- Read only. Run on a copy of the database.
SELECT n.gateway, n.value AS display_name,
       CASE WHEN v.value = 'on' THEN 'yes' ELSE 'no' END AS on_order_form,
       CASE WHEN p.gateway IS NULL THEN 'no' ELSE 'yes' END AS paypal_payments_active
FROM tblpaymentgateways n
LEFT JOIN tblpaymentgateways v ON v.gateway = n.gateway AND v.setting = 'visible'
LEFT JOIN tblpaymentgateways p ON p.gateway = 'paypal_ppcpv' AND p.setting = 'name'
WHERE n.setting = 'name' AND n.gateway IN ('paypal', 'paypalcheckout')
  AND (v.value = 'on' OR p.gateway IS NULL)
ORDER BY n.gateway;
