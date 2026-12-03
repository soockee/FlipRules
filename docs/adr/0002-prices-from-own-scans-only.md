# Prices and sold per day come from FlipRules' own scans only

Supersedes the "crowd file is read-only" half of [0001](0001-own-ah-scan-ahledger-crowd-file-read-only.md); FlipRules still runs its own full scan as 0001 describes.

AHledger's crowd file is only as fresh as the AHledger sync app makes it, and when the app isn't running it is a day or more old. The verdict and Max buy used its medians, so a flip could look profitable on yesterday's prices while the last full scan, 15 minutes old, said otherwise.

We decided every market number comes from FlipRules' own data: the cheapest listing from the last full scan or price check (under an hour old), the medians of the cheapest listings FlipRules saw over the last 24 hours and 7 days, and sold per day from listings that vanish between its full scans. AHledger's price file is not read; points it put into the price history are dropped at login.

## Considered options

- **Keep the crowd file as a fallback**: more items priced, but a stale fallback is the problem this fixes.
- **Use the crowd file only for sold per day**: far more scans behind it, but the user wants FlipRules independent of AHledger.

## Consequences

- An item FlipRules has never seen listed has no price until a scan or check finds one.
- Sold per day needs full scans a few hours apart before it shows, and reads high: cancelled and expired auctions count as sold.
- AHledger's auto-scan still has to be off (`/ahl auto off`), since the server allows one full scan per 15 minutes.
- Vendor prices for items the data files don't list still come from AHledger's vendor list, if installed: those are fixed prices, not the market.
