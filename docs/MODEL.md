# How the numbers are computed

`FSFinances` holds everything and answers every number the app shows. Amounts stay in their own currency (`FSMoneyBag`, one amount per currency): since the boliviano floats, a converted amount would change every day although nothing changed. A question that needs one currency (the goals, the net worth in all) is answered by converting with the rates of a date, as an estimate (`FSEstimate`, which keeps the rates it took). See [Currencies](#currencies).

## Data

- **Accounts** hold one currency each (BOB, EUR, later USD) and start from an opening balance. Their names are unique; an account a movement uses is in use and the app does not remove it.
- **Settings** hold the plan values (see [UI.md](UI.md), Plan). `changeSettings:` changes several of them and announces one change.
- **Movements** come from Money Manager: incomes, expenses and transfers, each with its date, account, category, subcategory, note and amount. They are imported from a Money Manager backup (`FSFinances>>#importBackup:`, see [Importing from Money Manager](#importing-from-money-manager)). A new import replaces every movement; nothing else is touched.
- **Exchange rates** come from three places: the official rate printed on each bank invoice; the BCB's daily rates of the dollar and the euro, downloaded when the app opens (see [BCB rates](#bcb-rates)); and rates typed by hand (what was got in the street). For a date, the rate closest in time is used, the earlier one on a tie; on the same day, a typed rate wins over the BCB's, which is a reference. A pair with no rate of its own goes through bolivianos.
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

## Currencies

Since the end of June 2026 the boliviano floats: the BCB publishes an official rate every day, and the rate in the street is another one. A converted amount would change every day although nothing was spent or saved, so the app keeps money in its own currency and converts only when a question needs one answer (decided on 2026-12-03).

Personal finance and accounting tools agree on this: YNAB recommends one budget per currency; Wise and Revolut keep a balance per currency and their total in one currency is an estimate at the current rate; GnuCash and hledger keep every amount in its own currency and convert only in reports, from a database of dated prices; IAS 21 translates money held in another currency at the closing rate of each reporting date, a dated snapshot that is never stored.

- **Stored in its own currency.** Accounts, movements, planned payments and goals keep their currency. No converted amount is ever stored.
- **What happened is shown per currency**: incomes, spending and savings per month, and the charts (one small chart per currency).
- **Converted only to answer a question that mixes currencies**: the emergency fund, the apartment goal and the total net worth. A conversion is an estimate, with the date of its rates.
- **The latest rate is used**, also for the future: no one knows a future rate, so the date a goal is reached is an estimate too.
- **Which rate**: a real exchange uses its own rate (the bank invoice); otherwise a rate typed for that day wins over the BCB's.

## BCB rates

A GitHub Action (`.github/workflows/bcb-rates.yml`) runs `tools/bcb_rates.py` every evening and adds the day's rates to `bcb-rates.csv` (date, currency, bolivianos per unit) on the `rates` branch, which holds nothing else, so the code's history stays clean. The rates are public data. The app downloads that file when it opens (`FSBcbRatesDownload`, in its one background process), keeps it in the data folder, and uses the last copy when it cannot download; Settings says up to which day the rates go. These rates are never saved in `data.ston`.

The source, checked on 2026-12-03: `https://www.bcb.gob.bo/librerias/indicadores/otras/otras_imprimir.php?qdd=DD&qmm=MM&qaa=YYYY` answers a day's table as HTML: the official rate (TCO) of the dollar (12.03 on 3 Dec 2026) and indicative rates of other currencies, the euro among them (13.04419). A day without a table (a weekend) answers the next one's, with its own date in its title; some days answer an empty page. Only the dollar's rate is official.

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
