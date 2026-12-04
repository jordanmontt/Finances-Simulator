# Currencies

Decided on 2026-12-03. Built: amounts per currency, the charts per currency and the dated estimates (see [MODEL.md](MODEL.md#rules) and [UI.md](UI.md)). Not built yet: the BCB's rates (below). Once they are built, what is left here moves into MODEL.md and this note is deleted.

## Why

Since the end of June 2026 the boliviano floats: the BCB publishes an official rate every day, and the rate in the street is another one. A converted amount changes every day although nothing was spent or saved, so the app keeps money in its own currency and converts only when a question needs one answer.

Personal finance and accounting tools agree on this:

- YNAB recommends one budget per currency; Actual has no multi-currency support; Monarch adds USD and CAD without converting, which is the mistake to avoid.
- Wise and Revolut keep a balance per currency; their total in one currency is an estimate at the current rate.
- GnuCash and hledger keep every amount in its own currency and convert only in reports, on request, from a database of dated prices; without a price, the amount stays unconverted.
- IAS 21 translates money held in another currency at the closing rate of each reporting date: a dated snapshot, never stored.

## The rule

- **Stored in its own currency.** Accounts, movements, planned payments and goals keep their currency. No converted amount is ever stored.
- **What happened is shown per currency.** Incomes, spending and savings per month, and the charts (one small chart per currency, only the currencies with movements in the period).
- **Converted only to answer a question that mixes currencies:** how far the emergency fund and the apartment goal are, and the total net worth, shown beside the balances per currency.
- **A conversion is an estimate, with its date and source**: `≈ 52,300 USD at the BCB rate of 3 Dec 2026`, beside the amounts per currency it comes from.
- **The latest rate is used**, also for the future: no one knows a future rate, so the date a goal is reached is an estimate too.
- **Which rate.** A real exchange uses its own rate (the bank invoice). Otherwise, a rate the user typed for that day (what they got in the street) wins over the BCB's official rate, which is a reference.

## Goals and projection

- **Emergency fund**: N months × the average monthly spending in bolivianos (the spending is in bolivianos; euros are minor expenses). Saved: the balances in bolivianos, plus dollars and euros converted, as an estimate.
- **Apartment goal**: in dollars, the currency homes are priced in (they are paid in bolivianos at the day's rate). Every saving counts: shown per currency, plus their total converted to dollars.
- **Projection**: per currency, in small charts. Only the date a goal is reached uses a converted estimate.

## BCB rates

Checked on 2026-12-03:

- `https://www.bcb.gob.bo/librerias/indicadores/otras/otras_imprimir.php?qdd=DD&qmm=MM&qaa=YYYY` answers the BCB's rate table of a day as HTML: the official rate (TCO) in bolivianos per dollar (12.03 on 3 Dec 2026), and indicative rates for other currencies, the euro among them (13.04419). `ultimo.php` in the same folder is today's table; `otras_imprimir2XLS.php` and `otras_imprimirODS.php` take the same parameters and answer Excel and ODS.
- A day without a table (a weekend) answers the table of the next one, with its own date in its title (asking for Sunday 15 Nov 2026 answers Monday 16 Nov). Some days answer an empty page (2 Jan 2026, 15 Jun 2024), with no table.
- The yearly history is a PDF (`https://www.bcb.gob.bo/tiposDeCambioHistorico/pdf.php?anio=2026`).
- Only the dollar's rate is official; the BCB says the others are indicative.

A GitHub Action fetches them once a day and keeps them as a CSV (date, currency, bolivianos per unit) on a branch of their own, `rates`, so the code's history stays clean. The rates are public data. The app downloads the CSV when it opens, keeps it in the data folder, and uses the last copy, with its date, when offline.
