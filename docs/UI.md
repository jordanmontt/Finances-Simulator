# The app's pages

Open the app with `FSApplication open`. It loads `~/Documents/FinancesSimulator-data/data.ston` (an empty file of finances the first time), saves after every change while the window is open, and stops saving when it closes. Another data folder is opened with `(FSApplication onFolder: aFileReference) run`.

Both can be opened at any time from the World menu, **FinancesSimulator**: *Open* and *Open the demo (made-up data)*.

`FSApplication demo` opens the app on made-up data, without reading or saving anything (`FSDemoApplication`). The data is made by a script, `FSDemoData`, each time the demo opens: day after day from six months ago up to today included, the spending of someone living in Cochabamba (rent, bills, food with the shop in its note, coffee, transport, leisure on Saturdays, now and then health), three contract payments with their bank invoices and taxes, a dollar rate and the payments still to come. Its amounts come from a random generator with a fixed seed. The window title says it is a demo, Settings says nothing is saved and does not export, and the data is forgotten when the window closes: the next demo starts afresh.

The window has one tab per page. Every page redraws itself after each change of the finances.

## Look

The pages share one look, set in `FSApplication>>#styleSheetData` (a Spec stylesheet for the Morphic backend) and a few helpers of `FSPresenter`:

- **Cards** (`FSCardPresenter`): a small caption, a large value and a grey detail line, on a lighter background. Used for the key numbers of Summary and Exchange.
- **Sections**: a bold heading and a grey line saying what the part shows.
- **Tables**: compact columns of fixed width, amounts right-aligned, dates like `2 Dec 2026`. Their columns cannot be sorted: the page gives the order (newest first), and sorting the text would put 10 Jan before 2 Jan. An empty last column takes the width left.
- **Errors** in red, under the form that caused them.

## Summary

- Four cards: the net worth (and in dollars), what was saved this month (income and spending), the average monthly spending (and the months it averages), and what the bank kept (and this year).
- The emergency fund and the apartment goal: a bar filled as far as each goal, its percentage (100 % only once it is done), what is saved of the goal and what is missing, and, for the apartment, how long it takes at the expected monthly pace. A full bar turns green.
- **What you will have**: one card per projection date still to come, with the net worth then and what makes it up (+ payments, − taxes, − spending). Without a date to come, a line says to add one in Plan.
- **Most expensive months**: the months by living expenses, taxes left out.

A number that needs an exchange rate not entered yet shows a dash, and its detail says which rate to add.

## Charts

Four charts, in bolivianos, drawn with Bloc Plotter:

- living expenses per month;
- savings per month, a loss in red;
- the net worth at the end of each month (today for this month), then the projections still to come, lighter;
- the living expenses by category, the largest on top.

Hovering a bar shows a tooltip with its month (or category) and amount, like `Dec 2026 · 4,400.00 BOB`, `Oct 2027, projected · …` or `Food · 5,100.00 BOB · 44 % of living expenses`.

When an exchange rate is missing, the net worth chart stays empty and its title says which rate to add.

## Movements

The movements imported from Money Manager, newest first, filtered by month, type and category. Columns: date, account (`BISA → Cash` for a transfer), category (`Food · Groceries` with its subcategory, `Transfer` for a transfer), amount and note. An income reads `+138,084.00 BOB` in green, an expense `-94.00 BOB`, and a transfer its amount in grey (`1,300.00 BOB → 100.00 EUR` between currencies). The footer adds up what is shown.

## Exchange

Three cards: what the bank kept in all (and per year), the bolivianos it paid on average per euro or dollar (the effective rate), and how many invoices and over which dates. Below, the bank's invoices ("Compra Moneda Extranjera"), newest first, with what the bank kept on each. An invoice is copied from the paper by hand: date, currency, amount, official rate, bank rate, total and discounts. Numbers can be typed as on the invoice (`138.084,00`, `13,01027`) or with a dot (`11.507`).

Two warnings:

- an invoice whose income is not among the movements (same date, same total): the Money Manager import is missing it or has it with another amount;
- an invoice that does not add up: the amount at the bank rate, less the discounts, is not the total, to the cent. It is kept as typed; check the paper.

## Plan

Two columns. On the left, the contract payments still to come (date, amount, whether they are invoiced and so pay taxes); on the right, the plan values: months of the emergency fund, the apartment goal in dollars, the tax rate of invoiced payments, the tax categories, the adaptation months and the projection dates. The plan values are filled once when the page opens, so a change elsewhere never overwrites what is being typed; **Save plan** checks every value and changes them all at once, or says which one cannot be read. At least one projection date is needed.

## Loan

How the home could be paid with a Bolivian home loan. The price and the down payment (in dollars) start from the apartment goal and what is saved for it; the monthly income (in bolivianos) must be typed. For the chosen term (5, 10, 15 or 20 years), the table has one row per social housing offer, when the home is cheap enough, and one per commercial offer and TRE path: the rate, the first and the highest monthly payment (insurance included), the total interest and the warnings.

Above the table: what is borrowed, what the home is worth in bolivianos and UFV, and whether it can be social housing. Below it: the source and date of every number. The rules are in [MODEL.md](MODEL.md#loans) and the researched values in [LOANS.md](LOANS.md).

## Settings

Two columns: the accounts with their opening balance and today's balance, and the exchange rates entered by hand (BOB for one unit of USD or EUR, more than zero). An account that a movement uses cannot be removed. The official rates printed on the invoices are used too; they are on the Exchange page.

**Export to CSV** writes every account, movement, invoice, rate and planned payment to `export/` inside the data folder.

## Typed values

Dates are `2026-11-30` or `30/11/2026`; months `2026-10` or `10/2026`; lists are separated by commas. A value that cannot be read is shown in red under the form, and nothing changes.

## Not built yet

- The Money Manager import: waits for an export file.
