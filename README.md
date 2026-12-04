# FinancesSimulator

A personal finance app written in Pharo, with a Toplo UI. It answers:

- how much I spend, per month and per category, and which months cost the most;
- how much I save each month, and what I own (net worth), each currency apart (the boliviano floats, so nothing is converted unless a question needs one currency);
- how much the bank keeps when it buys my euros, per payment and per year;
- how much I will have at the end of the year and when my contract ends;
- how my emergency fund (six months of spending) and my apartment goal are doing;
- what a Bolivian home loan would cost, social housing or commercial, bank by bank, with the source of every rate.

Movements are imported from [Money Manager](https://realbyteapps.com) backups; bank invoices, rates and planned payments are entered in the app. Everything can be exported to CSV.

Open it with `FSToploApplication open`, or try it on made-up data with `FSToploApplication demo`. Both are in the World menu, under FinancesSimulator. The data stays in `~/Documents/FinancesSimulator-data/`, outside this repository.

See [docs/UI.md](docs/UI.md) for the app's pages, [docs/MODEL.md](docs/MODEL.md) for how each number is computed, [docs/REBUILD.md](docs/REBUILD.md) to load it, and [AGENTS.md](AGENTS.md) for the project's rules.
