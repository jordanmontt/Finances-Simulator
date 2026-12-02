# How the numbers are computed

`FSFinances` holds everything and answers every number the app shows. Amounts per month are in bolivianos (BOB).

## Data

- **Accounts** hold one currency each (BOB, EUR, later USD) and start from an opening balance. Their names are unique; an account a movement uses is in use and the app does not remove it.
- **Settings** hold the plan values (see [UI.md](UI.md), Plan). `changeSettings:` changes several of them and announces one change.
- **Movements** come from Money Manager: incomes, expenses and transfers, with its columns (date, account, category, subcategory, note, amount). A new import replaces every movement; nothing else is touched.
- **Exchange rates** are entered by hand (for example the official BCB rate of the dollar). The official rate printed on each bank invoice is used too. For a date, the rate closest in time is used, the earlier one on a tie; a pair with no rate of its own goes through bolivianos.
- **Bank conversions** are copied from the bank's invoices ("Compra Moneda Extranjera"): date, foreign amount, official rate, bank rate, total in bolivianos, discounts. They are the detail of an income already imported from Money Manager, never extra income. A conversion whose income cannot be found (same date, same total) is reported, and so is one whose total is not the foreign amount at the bank rate less the discounts, to the cent (its expected total).
- **Planned payments** are the contract payments still to come, in euros, invoiced or not.

## Rules

- **Savings of a month** = incomes − expenses of that month. Transfers between accounts count as neither.
- **Taxes** are the expenses in the categories "impuesto" and "impuestos" (case does not matter; the list is a setting). They count in savings, but not in the average spend.
- **Average monthly spend** = the average living expenses (expenses minus taxes) of the averaged months: complete months only, without adaptation months (October 2026).
- **Net worth** = every account's balance, converted to one currency on the date.
- **Emergency fund** = 6 × the average monthly spend. It is filled first: it holds the net worth up to its target. It is part of the net worth, not an account.
- **Apartment goal** ($80,000): what is saved for it is the net worth beyond the emergency fund, in dollars. The monthly pace is the savings per month the projection to the last projection date expects; months to reach the goal = what is missing / pace, rounded up.
- **Projection** on a date = today's net worth + the planned payments until that date, valued at the effective rate (what the bank actually paid per euro so far) − 25 % taxes on the invoiced ones − the expected spend (what is left of the average this month, plus the average for every later month). The default dates are 31 December 2026 and 31 October 2027, the last month of the contract.
- **Bank cut** of a conversion = foreign amount × official rate − total paid. It is added up per year and in total. It is shown for analysis only; the projection already uses what the bank really pays.

## Not built yet

- The Money Manager importer: waits for an export file.
- The loan simulator: its design questions are still open. The Bolivian rules and bank rates it will use are in [LOANS.md](LOANS.md), with their sources and dates.
- The charts tab: waits for approval to load Bloc and Bloc Plotter.
