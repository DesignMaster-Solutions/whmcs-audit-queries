# WHMCS product not showing on the order form, or showing and impossible to order

You added a product or an add-on and clients cannot find it. Or they find it and cannot buy it: out of stock, no price, no payment method at checkout. WHMCS gives no warning, you just sell less. These read-only queries list the settings that cause it.

| Query | What a row means |
|---|---|
| [1-visible-product-in-hidden-group.sql](1-visible-product-in-hidden-group.sql) | The product is visible and its group is hidden, so the store menu never leads to it. |
| [2-out-of-stock.sql](2-out-of-stock.sql) | Stock Control is on and the quantity is zero. Clients see it and cannot order. |
| [3-no-price-to-order.sql](3-no-price-to-order.sql) | Every billing cycle is off in your default currency, or no price was ever saved. |
| [4-group-with-nothing-to-order.sql](4-group-with-nothing-to-order.sql) | A visible group whose products are all hidden or retired, or that has none. |
| [5-addon-on-no-product.sql](5-addon-on-no-product.sql) | An add-on set to Show on Order that no product offers, because nothing is selected under Applicable Products or what is selected was retired or deleted. |
| [6-no-payment-method-in-common.sql](6-no-payment-method-in-common.sql) | Two groups with no payment method in common. A cart with one item of each cannot be paid. `other_group` empty = that group has no method even alone. |
| [7-upgrade-leads-nowhere.sql](7-upgrade-leads-nowhere.sql) | Clients have this product and every upgrade option listed for it was retired or deleted. |

## Hidden, retired and out of stock are three different things

- **Hidden** takes a product off the order pages. [Anyone with the direct link can still buy it](https://docs.whmcs.com/9-1/products/product-tutorials/hide-or-retire-products/), and so can your staff. A hidden group works the same way.
- **Retired** stops new orders and leaves existing services alone.
- **Stock Control** [stops orders when the quantity runs out](https://docs.whmcs.com/9-1/products/products/) and leaves the product on the page. The quantity counts only while the box is ticked.

## What to do with a row

1. **Query 1:** decide which one is right. To sell it, clear Hidden on the group. To keep it for link-only sales, leave it. To stop selling, retire the product.
2. **Query 2:** raise the quantity, or turn Stock Control off if you do not really have a limit.
3. **Query 3:** turn on at least one cycle on the Pricing tab. A product you give away should be set to Free there.
4. **Query 4:** hide the group, or bring a product back.
5. **Query 5:** open the add-on and click the products that should offer it under [Applicable Products](https://docs.whmcs.com/9-1/products/configuration-options/product-addons/). `active_now` counts clients who already have it; they keep it either way.
6. **Query 6:** edit one of the two groups and tick a payment method the other one has. WHMCS [shows only the methods every group in the cart shares](https://docs.whmcs.com/9-1/products/product-groups/).
7. **Query 7:** on the product's Upgrades tab, select the plans you sell today.

## Nothing here and the product is still missing?

Open the store in a private window. If you are using a custom order form template, add `?carttpl=standard_cart` to the cart address: when the product shows up there, the template is hiding it. A second currency can also have no price while the default one does: [currency-missing-prices](../currency-missing-prices/).

## Seen on our own installs

We ran the seven queries on two live installs on WHMCS 9.1.

- Query 5 found four add-ons on the Brazilian one, priced and set to Show on Order for almost two months, with no product selected. No client has ever been offered them.
- Query 7 found one old hosting plan there, with an active client, whose only upgrade option was retired.
- Query 1 found one old store plan in a hidden group, left there on purpose.
- Queries 2, 3, 4 and 6 came back empty, and so did all seven on the US install. Those rows were only seen on synthetic data.

## Limits

- We have not checked what WHMCS shows for a visible group with nothing in it, or for an upgrade option that was retired. Look at the page as a client before you change anything.
- Query 2 skips hidden products, which can also run out while you sell them by link.
- Query 4 treats a group with a bundle shown in it as fine, even if the bundle expired.
- Query 6 reads the Show on Order Form box and the group settings. It does not know about gateways that hide themselves by country, currency or amount.
- Order form templates and hooks can hide products too, and the database does not show that.

## Test

`../test.sh product-not-showing` loads [test/fixture.sql](test/fixture.sql) (synthetic: quantity 0 without Stock Control, a price of 0.00, a product priced only in another currency, a group holding only a bundle, an add-on on a hidden product, a deleted upgrade option) and compares each query with `test/expected-N.tsv`. Then it applies [test/healthy.sql](test/healthy.sql) and expects no rows at all.

## Related

- A cycle that sells for 0.00 by mistake: [free-billing-cycles](../free-billing-cycles/)
- The order goes through and the account is never created: [wrong-server](../wrong-server/)
- Guide: [Find WHMCS prices missing in a currency](https://www.designmastersolutions.com/whmcs-addons/whmcs-currency-missing-prices/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- [Brasa Pricing Audit](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace) runs queries 2, 3 and 5 inside the WHMCS admin, with a link to each item. It does not check hidden groups, payment methods or upgrade options, so keep queries 1, 4, 6 and 7 for that.
