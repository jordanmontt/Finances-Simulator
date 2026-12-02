# Rebuilding the image

The development image is `money-simulator`, managed with [pharo-cli](https://github.com/jordanmontt/pharo-cli).

| What | Version |
| --- | --- |
| Pharo | 15 (pharo-cli template `150`, image format 68021, 64-bit) |
| Pharo MCP | v4.10.0, commit `32205ed7968fe3f49549c3412d2117724c6aaa63` (Evref-BL/MCP), server on port 4004 |
| Spec | Spec2, as shipped with Pharo 15 |
| STON | as shipped with Pharo 15 |

Steps:

1. `pharo new 150 money-simulator --no-open`
2. Load Pharo MCP v4.10.0 and start its server on port 4004 (see the `pharo` and `pharo-cli` skills).
3. Clone this repository and load it with Metacello:

   ```smalltalk
   Metacello new
   	baseline: 'FinancesSimulator';
   	repository: 'gitlocal:///Users/sebas/Documents/Git-Clones/FinancesSimulator/src';
   	load
   ```

Not loaded yet, waiting for approval: Bloc and Bloc Plotter, for the charts tab.
