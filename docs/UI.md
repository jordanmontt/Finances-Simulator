# The app's pages

Open the app with `FSToploApplication open`, or `FSToploApplication demo` on made-up data. Both are in the World menu, under **FinancesSimulator**: *Open* and *Open the demo (made-up data)*. A navigation on the left and one page on the right: Summary, Charts, Movements, Exchange, Plan, Loan and Settings.

The app loads `~/Documents/FinancesSimulator-data/data.ston` (an empty file of finances the first time), saves after every change while the window is open, and stops saving when it closes. Another data folder is opened with `(FSToploApplication onFolder: aFileReference) run`. Do not open two windows on the same folder at once: each holds its own copy of the finances.

The demo opens the app on made-up data, without reading or saving anything (`FSToploDemoApplication`). The data is made by a script, `FSDemoData`, each time the demo opens: day after day from six months ago up to today included, the spending of someone living in Cochabamba (rent, bills, food with the shop in its note, coffee, transport, leisure on Saturdays, now and then health), three contract payments with their bank invoices and taxes, a dollar rate and the payments still to come. Its amounts come from a random generator with a fixed seed. The window title says it is a demo, and the data is forgotten when the window closes: the next demo starts afresh.

Every page redraws itself after each change of the finances.

## Look

The look is a Toplo theme, `FSTheme`: Toplo's raw theme plus the app's colours as tokens (`fs-color-card`, `fs-color-navigation`, `fs-color-text-secondary`, `fs-color-gain`, `fs-color-loss`, `fs-color-goal`, `fs-color-goal-reached`, and `fs-color-warning`, `fs-color-warning-border`, `fs-color-warning-text` for warnings). The app's elements have skins that read them:

- **Cards** (`FSCardElement`, `FSCardSkin`): a small grey caption, a large bold number and a grey detail line, on a light card with rounded corners. Charts and tables sit on the same cards.
- **Text** (`FSLabel`): captions, key numbers, headings, details and plain text, each with its size, weight and colour token. Money saved is green with a plus, money lost red. Captions and details are a dark grey (`fs-color-text-secondary`), not Toplo's lighter `color-text-secondary`: it keeps at least 12:1 contrast (WCAG) on the page, the cards and the navigation, which `FSThemeTest` checks.
- **Goals** (`FSGoalElement`): the goal and how far it is, a bar (`FSProgressBar`) that fills in green once the goal is reached, what is saved and missing, and when it will be reached.
- **Sections**: a bold heading and a grey line saying what the part shows.
- **Tables**: one line per row, amounts right-aligned under a right-aligned header.
- **Warnings** (`FSWarningSkin`): an amber box with dark brown text (at least 12:1, `FSThemeTest`), each warning in bold with its explanation below; the rows they are about carry a small amber mark.
- **Long text** (`FSLabel>>#beWrapped`): explanations, hints and sources go on to the next line at the edge of their card, instead of being cut.
- **Forms**: a caption above each field (`ToTextField`, or a `ToSingleSelectElement` to choose), the button on the line of the fields, and a message below, in red only for an error.
- **Charts** (`FSBarChartElement`, Bloc Plotter): bars with a tooltip under the mouse, like `Dec 2026 · 4,400 BOB`. Money is never converted to draw it: a chart shows one currency, and a question asked in several currencies gets one small chart per currency, each with its own scale, only for the currencies that hold or move money (see [MODEL.md](MODEL.md#currencies)).
- **Amounts in several currencies** read `200 BOB · 12 EUR`. An amount converted to one currency is an estimate, `≈`, with the date of its rates.

## Summary

- Four cards: the net worth in each currency (`128,484 BOB · 1,500 EUR`, and below about how much in all in bolivianos: `≈ 147,999 BOB at the rates of 30 Nov 2026`), what was saved this month in each currency, with its sign (income and spending), the average monthly spending in each currency (and the months it averages), and what the bank kept (and what share of the euros' official value that is).
- The emergency fund (months of the spending in bolivianos) and the apartment goal (in dollars): a bar filled as far as each goal, its percentage (100 % only once it is done), what is saved of the goal and what is missing, and, for the apartment, how long it takes at the expected monthly pace. Savings in other currencies count converted: the line says so, `other currencies ≈ at the rates of 30 Nov 2026`. A full bar turns green.
- **Your net worth, past and projected**: one chart per currency, a bar per month (its end, or today for this month), then a lighter bar per projection date still to come. Hovering a projection tells its parts: `31 Oct 2027, projected · 312,400 BOB · +280,000 payments · -70,000 taxes · -45,000 spending`.
- **Most expensive months**: the six months that cost the most in bolivianos, living expenses only (taxes left out), as a table beside their bars.

The total in bolivianos and the goals need exchange rates: while one is missing, they say which rate to add.

## Charts

Four cards, drawn with Bloc Plotter and filling the page, each with one small chart per currency:

- living expenses per month;
- savings per month, a loss in red;
- the net worth at the end of each month (today for this month), then the projections still to come, lighter; it takes two thirds of its row;
- the living expenses by category, the largest on top.

Hovering a bar shows a tooltip with its month (or category) and amount, like `Dec 2026 · 4,400 BOB` or `Food · 5,100 BOB · 44 % of living expenses`.

The projections need the rate the bank paid for euros: without a bank invoice, the net worth charts show the months only, and their title says so.

## Movements

The movements imported from Money Manager, newest first, filtered by month, type and category; the number they let through is on the right of the filters. The page opens on the latest month; *All months* is the first option of the month filter.

- Three cards add up what is shown, each currency apart: the income (green with a plus), what was spent, and how many transfers between accounts.
- Each movement shows its date, what it is (`Food · Groceries` with its subcategory, `Transfer` for a transfer), below it in grey the account (`BISA → Cash` for a transfer) and the note, and on the right the amount: an income reads `+138,084.00 BOB` in bold green, an expense `-94.00 BOB`, and a transfer its amount in grey (`1,300.00 BOB → 100.00 EUR` between currencies).
- Beside them, **Spent by category, BOB** (one chart per currency spent in the month): what the chosen month cost by category, living expenses only, whatever type and category are chosen. Clicking a category shows its movements.

## Exchange

- Three cards: what the bank kept in all (its share of the official value, and what it kept per year), the bolivianos it paid on average per euro or dollar (the effective rate), and how many invoices and over which dates.
- **Invoices**: the bank's invoices ("Compra Moneda Extranjera"), newest first: date, amount, official rate, bank rate, what was received, what the bank kept, and the share it kept as a red bar beside its percentage. The bar of the invoice that kept the most is full; the others are a part of it, so they compare at a glance. *Remove selected* removes the chosen invoice.
- **Add an invoice**: copied from the paper by hand: date, currency, amount, official rate, bank rate, total and discounts. Numbers can be typed as on the invoice (`138.084,00`, `13,01027`) or with a dot (`11.507`). The message below says the invoice was added, or in red which value cannot be read.

Under the table, an amber box lists what to check, with a mark on each invoice it is about:

- **No income in Money Manager**: the app looks for an income of the invoice's total on its date and finds none. Add it in Money Manager, or fix its date or amount there.
- **The numbers don't add up**: the amount at the bank rate, less the discounts, is not the total typed, to the cent: `9,500.00 EUR × 11.51 − 0.00 BOB discounts = 109,345.00 BOB, but the total typed is 100,000.00 BOB (9,345.00 BOB less)`. The invoice is kept as typed; check the rate and the total on the paper.

## Plan

Two cards side by side.

- **Payments still to come**: the contract payments not received yet, by date, with their amount and whether they are invoiced (`Yes, pays taxes`) or not. *Remove selected* removes the chosen one. Below, **Add a payment**: date, currency, amount and *Invoiced, so it pays taxes*; the message under it says the payment was added, or in red which value cannot be read.
- **Plan**: the values the Summary and the charts use, each under its name with a grey line saying what it means and how to type it: months of the emergency fund, the apartment goal in dollars, the tax rate of invoiced payments, the tax categories, the adaptation months and the projection dates. They are filled once when the page opens, so a change elsewhere never overwrites what is being typed. Beside **Save plan**: *Nothing changes until you save. Every value is checked first; if one cannot be read, none changes.* At least one projection date is needed.

## Loan

How the home could be paid with a Bolivian home loan.

- **Your home**: the price and the down payment (in dollars) start from the plan, the apartment goal and what is saved for it; the monthly income (in bolivianos, after taxes) must be typed, and until it is, the page says so instead of showing offers. The term is 5, 10, 15 or 20 years; choosing another one simulates again. *A year of rent can be proven* is explained beside it: for social housing, the bank asks for less income when a year of rent paid can be shown (2.50 times the payment instead of 2.85, for example). **Simulate** shows the offers, or says in red which value cannot be read.
- Three cards: what is borrowed (the price less the down payment), what the home is worth in bolivianos and UFV, and whether it can be social housing (`Yes, at 6.00 %`, or `No` when it is worth more than 400,000 UFV).
- **Offers over 10 years**: one row per social housing offer, when the home is cheap enough, and one per commercial offer and path of the TRE. Each row has the bank and the kind of loan in bold, the rate below (`12.25 % for 12 months, then TRE + 12.25 %`) with the path of the TRE in grey (`TRE rises 0.5 points a year, up to 8 %`), each warning on its own line in amber, and on the right the first and the highest monthly payment (insurance included), the total interest and the total to pay.
- **Sources**: where every number comes from, with its date. Rates change: check them again before deciding. They are folded under *Show the sources*, so the offers have the room.

The rules are in [MODEL.md](MODEL.md#loans) and the researched values in [LOANS.md](LOANS.md).

## Settings

Two cards side by side, then the data.

- **Accounts**: named as in Money Manager, with their opening balance (what they held before the first movement) and today's balance. *Remove selected* removes the chosen account, only when no movement uses it. Below, **Add an account**: name, currency (BOB, EUR or USD) and opening balance; the message says the account was added, or in red what is wrong.
- **Exchange rates**: the bolivianos for one dollar or euro, typed by hand, by date (`1 USD = 11.96 BOB`). Under the title, up to which day the BCB's rates go (`BCB rates up to 3 Dec 2026`), and why when they could not be updated (the last copy is used); a typed rate wins over the BCB's on the same day. The official rates printed on the invoices are used too; they are on the Exchange page. Below, **Add a rate**: date, currency (USD or EUR) and BOB for one unit, more than zero.
- **Your data**: where the data is saved (the demo says nothing is saved), and two buttons:
  - **Import from Money Manager** reads the newest Money Manager backup (`.mmbak`) in `import/` inside the data folder, and replaces every movement with its own (see [MODEL.md](MODEL.md#importing-from-money-manager)). The message says how many movements and new accounts it brought and from which file, or in red why nothing was imported: no backup there yet, or an account in another currency.
  - **Export to CSV** writes every account, movement, invoice, rate and planned payment to `export/` inside the data folder, and says where.

  The demo can do neither.

## Typed values

Dates are `2026-11-30` or `30/11/2026`; months `2026-10` or `10/2026`; lists are separated by commas. A value that cannot be read is shown in red under the form, and nothing changes.

