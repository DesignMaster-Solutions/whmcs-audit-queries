# WHMCS domain renewal price not updating

Raising a price in Domain Pricing changes new orders only. Every domain already on the books keeps renewing at the amount saved on it when it was ordered, and a 0.00 or a missing price in the list costs you the registrar fee in silence. These read-only queries find both.

| Query | What a row means |
|---|---|
| [1-registration-or-renewal-at-zero.sql](1-registration-or-renewal-at-zero.sql) | An extension and currency whose 1-year registration or renewal is 0.00. A blank field saved as 0.00 instead of -1 (off): unless it is a real offer, you pay the registrar for every order or renewal. |
| [2-sold-but-never-renewable.sql](2-sold-but-never-renewable.sql) | Registration is on, and every renewal term is off or the renewal row is missing. The client cannot renew and the domain lapses. A 1-year renewal off with a 2-year one on is fine and left out. |
| [3-renewal-under-half-of-registration.sql](3-renewal-under-half-of-registration.sql) | Renewal below half of the registration price. Usually the two columns were swapped, or an old registrar price stayed in the renewal column. Exactly half is left out. |
| [4-transfers-at-zero.sql](4-transfers-at-zero.sql) | A transfer at 0.00. A transfer in carries a paid year at the registrar, so you pay that year for the client. `.br` and `.uk` are left out because those registries transfer for free. |
| [5-active-domains-renewing-under-todays-price.sql](5-active-domains-renewing-under-todays-price.sql) | Each active domain whose next renewal is invoiced under today's renewal price for the same term, in the client's currency, biggest gap first. Do Not Renew, free domains and one-cent rounding are left out. |

Queries 1 to 4 read the default price list (`tsetupfee = 0`). If you sell domains to a client group at its own price, check that slab on the Pricing screen by hand.

## Seen on our own installs

Queries 1 to 4 return nothing on both of our live WHMCS. Query 5 returns 118 active domains on our Brazilian install, renewing 10 to 30 reais under today's price (10.17 on average), and nothing on the US one. Nothing was wrong with the price list there: the price went up and the domains already sold kept the old amount, which is how WHMCS works.

## Before you act

- Run on a copy of the database or with a read-only user.
- Fix the price list in Configuration > System Settings > Domain Pricing (type -1 to turn a term off, not 0).
- To move existing domains to the new price, use Addons > Bulk Pricing Updater, which ships with WHMCS: pick the extensions that share one price, the Active and Pending statuses, one registration period and one currency. It cannot be undone, so keep the output of query 5 first. Whether to tell clients before, or keep loyal ones at the old price, is your call.
- Utilities > Registrar TLD Sync updates the price list from the registrar cost plus your margin. It does not touch domains already registered, so run query 5 again afterwards.

## Test

`../test.sh` loads [test/fixture.sql](test/fixture.sql) (synthetic: one extension for each broken case, plus the ones that must not match: a client group slab at 0.00, a renewal at exactly half, free transfers on `.com.br` and `.co.uk`, a retired extension, a 2-year-only renewal, and domains set to Do Not Renew, expired, free, one cent under, or paid in another currency) and compares each query with `test/expected-N.tsv`.

## Full guide and the addon

- Renewals paid and never done at the registrar: [domain-not-renewed](../domain-not-renewed/)
- Step-by-step guide: [Find the WHMCS domains still renewing at an old price](https://www.designmastersolutions.com/whmcs-addons/whmcs-domain-renewal-price/?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace)
- Queries 1 to 4 inside the WHMCS admin, for every extension and currency, with products, promo codes and tax: [Brasa Pricing Audit on the WHMCS Marketplace](https://marketplace.whmcs.com/product/9275-brasa-pricing-audit?utm_source=github&utm_medium=referral&utm_campaign=whmcs-marketplace). Query 5 is not in the addon; it never changes a price.
