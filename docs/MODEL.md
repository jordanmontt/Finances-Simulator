# How the numbers are computed

`FSFinances` holds everything and answers every number the app shows. Amounts stay in their own currency (`FSMoneyBag`, one amount per currency): since the boliviano floats, a converted amount would change every day although nothing changed. A question that needs one currency (the goals, the net worth in all) is answered by converting with the rates of a date, as an estimate (`FSEstimate`, which keeps the rates it took). See [CURRENCIES.md](CURRENCIES.md).

## Data

- **Accounts** hold one currency each (BOB, EUR, later USD) and start from an opening balance. Their names are unique; an account a movement uses is in use and the app does not remove it.
- **Settings** hold the plan values (see [UI.md](UI.md), Plan). `changeSettings:` changes several of them and announces one change.
- **Movements** come from Money Manager: incomes, expenses and transfers, each with its date, account, category, subcategory, note and amount. They are imported from a Money Manager backup (`FSFinances>>#importBackup:`, see [Importing from Money Manager](#importing-from-money-manager)). A new import replaces every movement; nothing else is touched.
- **Exchange rates** are entered by hand (for example the official BCB rate of the dollar). The official rate printed on each bank invoice is used too. For a date, the rate closest in time is used, the earlier one on a tie; a pair with no rate of its own goes through bolivianos.
- **Bank conversions** are copied from the bank's invoices ("Compra Moneda Extranjera"): date, foreign amount, official rate, bank rate, total in bolivianos, discounts. They are the detail of an income already imported from Money Manager, never extra income. A conversion whose income cannot be found (same date, same total) is reported, and so is one whose total is not the foreign amount at the bank rate less the discounts, to the cent (its expected total).
- **Planned payments** are the contract payments still to come, in euros, invoiced or not.

## Rules

- **Savings of a month** = incomes − expenses of that month, each currency apart. Transfers between accounts count as neither.
- **Taxes** are the expenses in the categories "impuesto" and "impuestos" (case does not matter; the list is a setting). They count in savings, but not in the average spend.
- **Average monthly spend** = the average living expenses (expenses minus taxes) of the averaged months, each currency apart: complete months only, without adaptation months (October 2026).
- **Net worth** = every account's balance, each currency apart. In one currency, it is an estimate at today's rates.
- **Conversion**: for a date, the rate closest in time (see Exchange rates); a pair without a rate of its own goes through bolivianos. An estimate keeps the rates it took and is dated by the oldest of them.
- **Emergency fund** = 6 × the average monthly spend in bolivianos, where the living costs are (euros are minor expenses). It is filled first: it holds the net worth, estimated in bolivianos, up to its target. It is part of the net worth, not an account.
- **Apartment goal** ($80,000, the currency homes are priced in): what is saved for it is the net worth beyond the emergency fund, estimated in dollars: every saving counts. The monthly pace is the savings per month the projection to the last projection date expects; months to reach the goal = what is missing / pace, rounded up.
- **Projection** on a date = today's net worth + the planned payments until that date − 25 % taxes on the invoiced ones − the expected spend (what is left of the average this month, plus the average for every later month), each currency apart. The planned payments are in euros, but the bank converts them on arrival: they are projected in bolivianos at the effective rate (what the bank actually paid per euro so far). The monthly pace of the apartment goal is the projection's change, estimated in dollars. The default dates are 31 December 2026 and 31 October 2027, the last month of the contract.
- **Bank cut** of a conversion = foreign amount × official rate − total paid. It is added up per year and in total. It is shown for analysis only; the projection already uses what the bank really pays.

## Loans

The loan simulator does not use `FSFinances`: it takes a price, a down payment, a monthly income and an `FSLoanMarket`, the values researched on one date (`FSLoanMarket december2026`, the same as [LOANS.md](LOANS.md)). Every value comes with an `FSSource`: its URL and the date it was checked. When the research is done again, add a new market method rather than changing the old one.

- **What is borrowed** = (price − down payment) × the official dollar rate, in bolivianos. The home's value in UFV = price × the dollar rate / the UFV.
- **Social housing** (DS 1842): an apartment worth at most 400,000 UFV. Its rate is the cap of its band (5.5 %, 6.0 % or 6.5 %), fixed for the whole term. The income must be at least 2.50, 2.85 or 3.33 times the highest payment, by band (2.22, 2.50 or 2.85 with a year of proven rent); otherwise the scenario warns.
- **Commercial:** the bank's first rate for 12 months, then the TRE of that year + the bank's spread. Three TRE paths from 3.83 %: it stays, it rises 0.5 points a year, it rises 1 point a year; the rising paths stop at 8 %, the low end of what new term deposits pay (the market's TRE ceiling, with its source). Assumption, not verified: the rate changes once a year.
- **Payment** (French system): payment = balance × r / (1 − (1 + r)^−n), with r = annual rate / 12 and n the months left. It is recomputed whenever the rate changes. Every month, interest = balance × r; interest, payment and insurance are rounded to the cent; the last payment pays off the balance.
- **Insurance**, added to the payment: desgravamen (each bank's yearly rate / 12) on the balance owed at the start of the month, and property insurance (0.235 % a year / 12) on the price in bolivianos, taken as the appraised value.
- **Warnings:** a term longer than the bank gives today; for social housing, too little income for the payment. A home above 400,000 UFV gets only commercial scenarios.

The payments of the tests and acceptance tests were checked against an independent reference in Python with exact fractions.

## Importing from Money Manager

Money Manager's backup (Backup, an `.mmbak` file) is an SQLite database. `FSMoneyManagerBackup` reads it with Pharo-SQLite3, all at once, and closes it; nothing is written to it.

- **Accounts** (table `ASSETS`): their name, without the spaces Money Manager may keep around it, and their currency (`CURRENCY`). An account the app already has, by name, keeps its opening balance; an account in another currency stops the import, and nothing changes. The others are added at a zero opening balance, as Money Manager starts them.
- **Movements** (table `INOUTCOME`, deleted ones left out), oldest first: `DO_TYPE` 0 is an income, 1 an expense. A transfer is two rows sharing `txUidTrans`: type 3 takes the money out of its account, type 4 puts it into its own; they make one transfer, each amount in its account's currency. Type 7, Money Manager's *modify balance*, raises an account to what it holds: it is imported as an income in the category *Balance adjustment*. Any other type stops the import, and says so.
- **Each movement:** the date the user sees (`WDATE`), the amount in its account's currency (`AMOUNT_ACCOUNT`, to the cent), the note (`ZCONTENT`). A category with a parent (`ZCATEGORY.pUid`) is a subcategory of it. Category names stay as the user wrote them, emoji included. Money Manager's description (`ZDATA`) is not imported.
