# Bolivian home loans and deposits

## The simulator's design (decided on 2 December 2026)

- **Two kinds of loan, side by side:** social housing (VIS), at its band's rate cap, fixed for the whole term; and commercial, at each bank's first rate for 12 months, then TRE + the bank's spread. Terms of 5, 10, 15 and 20 years.
- **Three TRE paths** for the commercial loans: it stays at 3.83 %; it rises 0.5 points a year (as in 2026); it rises 1 point a year. Both rising paths stop at **8 %**, the low end of what new term deposits pay (8–10 %, BCB, November 2026): the TRE is an average of what banks pay on all their deposits, savings accounts at about 2 % included, so it should stay below that. Without a ceiling, the TRE would reach 22.8 % in 20 years and BCP's rate 32.8 %, which is not realistic. Assumption, not verified: the variable rate changes once a year, with the TRE of that year.
- **Fixed payment (French system).** When the rate changes, the payment is recomputed for the balance and the months left. Interest and payments are rounded to the cent every month; the last payment pays off what is left.
- **Insurance is in the payment:** desgravamen on the balance still owed, property insurance on the appraised value.
- **Warnings:** a payment above the VIS income limit for the band, a term longer than the bank gives today, and a home too expensive to be social housing.
- **Every rate shows its source and the date it was checked.**
- **Offers included** (`FSLoanMarket december2026`): those with a known term and desgravamen.
  - Social housing: BISA, BCP and Banco Unión.
  - Commercial: BISA, BCP, Banco Ganadero and Banco Unión.
  - Left out until their desgravamen (and FIE's exact rate) is found: Banco Económico, Mercantil and FIE.
  - Property insurance: 0.235 % a year, the middle of the 0.23–0.24 % found.

Facts for the loan simulator follow. They were researched on **2 December 2026** from the sources linked below. The app must show each rate with its source and date, because they change: check them again before relying on them.

**Low confidence** marks a figure that no official tariff states.

## Reference values on 2 December 2026

| Value | Figure | Source |
| --- | --- | --- |
| UFV | 3.38555 | BCB |
| Official dollar rate (TCO) | Bs 11.96 | BCB |
| Banks' buying rate for dollars | Bs 11.51–12.00 | bank boards |
| TRE in bolivianos, valid in December | 3.83 % | [BCB TRE 2026](https://www.bcb.gob.bo/webdocs/tasas_interes/otras_tasas/NUEVA%20TRE%20GESTION-2026.pdf) |

**Floating dollar.** The boliviano floats since 26 June 2026 (RM 245 and BCB RD 88/2026). The TCO was the weighted average of the banks' dollar purchases. Since RD 142/2026 it is their weighted median.

**TRE.** The TRE (*tasa de referencia*) rose every month in 2026, from 3.34 % to 3.83 %. It is the banks' past cost of funds, while new term deposits pay 8–10 %, so it is expected to keep rising.

**The goal in UFV.** The US$80,000 goal is Bs 956,800, or 282,613 UFV at the values above. That is inside the 255,001–380,000 UFV band. The band follows the appraisal in Bs and UFV, so the same dollar price can change band when the exchange rate moves. The band limits in dollars at the values above:

| UFV | Dollars | Meaning |
| --- | --- | --- |
| 255,000 | ≈ $72,200 | end of the 5.5 % band |
| 380,000 | ≈ $107,600 | end of the 6.0 % band |
| 400,000 | ≈ $113,200 | most an apartment can cost to be social housing |
| 460,000 | ≈ $130,200 | end of the 6.5 % band |

## Social housing (VIS)

Rules from [DS 1842](https://www.bcb.gob.bo/webdocs/normativa/2013%20-%20DS%201842%20-%20R%C3%A9gimen%20Tasa%20Inter%C3%A9s%20Vivienda%20Social.pdf), unchanged in 2026.

**Rate caps by the home's value:**

| Value (UFV) | Rate cap |
| --- | --- |
| up to 255,000 | 5.5 % |
| 255,001–380,000 | 6.0 % |
| 380,001–460,000 | 6.5 % |

**The rate is fixed** for the whole term in practice. DS 2055 forbids tying regulated rates to the TRE.

**Conditions:**

- the apartment is worth at most 400,000 UFV;
- it is the buyer's only home: a sworn declaration and a "Certificación Nacional de No Propiedad";
- the loan is in bolivianos.

**Income needed.** Income must be a minimum multiple of the monthly payment. The lower multiple applies with at least one year of proven rent.

| Value (UFV) | Income ≥ payment × | Payment ≤ income × | With a year of proven rent |
| --- | --- | --- | --- |
| up to 255,000 | 2.50 | 40 % | 2.22 |
| 255,001–380,000 | 2.85 | 35.1 % | 2.50 |
| 380,001–460,000 | 3.33 | 30 % | 2.85 |

**FOGAVISP guarantee.** [DS 4666](https://www.bcp.com.bo/Content/descargas/Decreto_Supremo_N_4666.pdf) allows 100 % financing. BCP and Banco Unión offer it; Banco Económico only for its salaried premium clients. Its fee was not found.

**Terms.** The law sets no maximum term, but banks have shortened theirs:

| Bank | Term |
| --- | --- |
| Unión | 5 years (up to 380,000 UFV) |
| BISA | 10 years |
| FIE | 5 years |
| BCP | 25 years with 100 % financing |
| Mercantil | 30 years |
| Ganadero | 5, 7 or 10 years by band (unclear whether these are terms) |
| Económico | 1, 2 or 3 years by band (unclear whether these are terms) |

The press reports terms falling from 25–30 to 10–15 years, and some banks asking for a 50 % down payment ([El Deber, May 2026](https://eldeber.com.bo/dinero/vivienda-social-deja-ser-accesible-cuotas-duplican-bajan-plazos_1779224100)).

**Banks have less reason to lend.** DS 5562 (March 2026) lowered how much of their lending banks must keep in social housing and production (multiple banks: 60 % → 50 %). DS 5776 (November 2026) changed only the production caps.

## Commercial home loans

In bolivianos. The rate is usually fixed for 12 months; after that it is the TRE plus a spread fixed for the life of the loan.

| Bank | First period | Then | Longest term / financing | Source |
| --- | --- | --- | --- | --- |
| BISA | 12.25 % for 12 months | TRE + 12.25 % | 25 years / 80 % | [tariff, 2 Dec 2026](https://sjoven.bisa.com/assets/upload/files/TARIFARIO%20ACTUALIZADO.pdf) |
| BCP | 11.50 % for 12 months | TRE + 10.00 % | 25 years / 80 %; income from Bs 6,100 | [tariff](https://www.bcp.com.bo/Tarifario/Tasas_Activas_Tarifario) |
| Ganadero | 12.25 % for 12 months | TRE + 12.25 % | 30 years | [tariff](https://prodbgwebportal.blob.core.windows.net/assets/pdf-tarifario.pdf) |
| Económico | 11.50 % for 12 months | TRE + 11.00 % | 20 years | [tariff](https://baneco.com.bo/assets/content/docs/footers/tarifario/Tarifario%20Tasas%20Activas%20y%20Pasivas-0192.pdf) |
| Económico, salary paid there | 10.99 % | TRE + 9.99 % | 20 years | same |
| Unión | 8.50 % for 1 year | TRE + 8.50 % | 25 years / 80 % | [Unicasa](https://www.bancounion.com.bo/Unicasa) |
| Mercantil | 12.49 % | TRE + 12.49 % | 30 years | not found |
| FIE | 12–16 % | — | 20 years | FIE tariff |

**From the second year**, with the TRE at 3.83 %:

| Bank | Rate |
| --- | --- |
| BISA, Ganadero | ≈ 16.1 % |
| Económico | ≈ 14.8 % |
| BCP | ≈ 13.8 % |
| Unión | ≈ 12.3 % |

For comparison, the BCB average for multiple banks' home loans in bolivianos, October 2026, was 9.27 % nominal and 11.52 % effective.

**How the rate is applied:**

- the monthly rate is the annual rate / 12 (ASFI);
- the variable rate is the TRE in force when each period starts, plus the spread;
- it goes down as well as up.

**Payments.** A fixed monthly payment (French system) seems to be the norm. No source says which banks offer decreasing payments (German system): *not verified*.

**Self-employed income has to be proven:**

- BCP: 12 months of activity and the last 3 IVA returns;
- Unión: a year of continuity;
- other banks: 6 months of statements.

**Dollar mortgages are marginal.** FIE lends at 12–16 %; the BCB shows almost no home lending in dollars in 2026.

## Insurance and costs added to the payment

**Desgravamen** (life cover), charged on the balance still owed:

| Bank | Rate |
| --- | --- |
| BISA | 1.2 % a year (0.10 % a month), one debtor |
| BCP | 1.15 % a year |
| Ganadero | 1.1952 % a year |
| Unión | about 0.08 % a month |

**Property insurance:** about 0.23–0.24 % a year of the appraised value (BCP, Ganadero).

**One-off costs** (*low confidence*):

- appraisal: about US$100–300;
- notary and Derechos Reales: about 0.5–1.5 %;
- transfer tax: 3 %, legally paid by the seller.

## What deposits pay (bolivianos)

[BCB weighted effective rates](https://www.bcb.gob.bo/webdocs/tasas_interes/PUBLICACION%202026%2011%2016%20TASAS%20ACT%20Y%20PAS.xlsx), week of 16–22 November 2026:

| Bank | 360 days | 720 days |
| --- | --- | --- |
| BNB | 4.99 % | 9.28 % |
| BMSC | 10.48 % | 8.56 % |
| BCP | 7.45 % | 8.14 % |
| BISA | 4.63 % | — |
| Unión | 5.57 % | 8.20 % |
| Económico | 9.43 % | 9.52 % |
| Ganadero | 8.46 % | 9.30 % |
| FIE | 8.90 % | 9.18 % |
| Fortaleza | 10.37 % | 10.72 % |

**Promotions:**

- Ganadero: term deposit opened in its app, 8 % for 360 days;
- Económico: "DPF Flexible", 8.5 % for 360 days;
- FIE: "DPF+", 9 % for 361–540 days.

**BISA's posted rates:** 5.5 % for 361–540 days, 6.5 % for 721–1080 days.

**Savings accounts** pay at least 2 % on balances in bolivianos up to Bs 100,000 (DS 5403). Dollar deposits pay about 0–0.2 %.

## Not found

- BNB's and Mercantil's official tariffs;
- which banks offer decreasing payments (German system);
- the FOGAVISP fee;
- official appraisal and notary fees;
- ASFI's current wording of the social housing rules.
