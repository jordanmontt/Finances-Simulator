# Rebuilding the image

The development image is `money-simulator`, managed with [pharo-cli](https://github.com/jordanmontt/pharo-cli).

| What | Version |
| --- | --- |
| Pharo | 15 (pharo-cli template `150`, image format 68021, 64-bit) |
| Pharo MCP | v4.10.0, commit `32205ed7968fe3f49549c3412d2117724c6aaa63` (Evref-BL/MCP), server on port 4004 |
| STON | as shipped with Pharo 15 |
| Bloc | v3.1.1, the one Toplo v0.12.1 loads (Bloc Plotter v0.5.1 asks for v3.1.0; the newer one is kept) |
| Bloc Plotter | v0.5.1 (`Core`); the baseline loads it |
| Toplo | v0.12.1, with Album v0.12.1; the baseline loads it |
| Pharo-SQLite3 | v2.2.8 (`Core`), for reading Money Manager backups; the baseline loads it. It uses the SQLite library of the system (3.54.0 on macOS) |

Steps:

1. `pharo new 150 money-simulator --no-open`
2. Load Pharo MCP v4.10.0 and start its server on port 4004 (see the `pharo` and `pharo-cli` skills).
3. Clone this repository and load it with Metacello:

   ```smalltalk
   Metacello new
   	mvs;
   	dev: 'FinancesSimulator' repository: 'gitlocal:///Users/sebas/Documents/Git-Clones/FinancesSimulator/src';
   	dev: 'BitmapCharacterSet' repository: 'github://pharo-contributions/BitmapCharacterSet:v1.2.x/src';
   	dev: 'OrderPreservingDictionary' repository: 'github://pharo-contributions/OrderPreservingDictionary:v1.6.x/src';
   	load
   ```

   `mvs` (minimal version selection) takes the highest version any project asks for, so Bloc v3.1.1 (from Toplo) wins over v3.1.0 (from Bloc Plotter); without it, Metacello keeps the first Bloc it meets. A local checkout has no versions, so it is loaded with `dev:`; so are the two libraries the XML parser brings at a branch, which MVS cannot compare with a version. This is how the image was upgraded on 2026-12-02; a fresh image was not rebuilt with it.

Loading Bloc and Toplo takes more than 10 minutes. Bloc v3.1.0's SDL2 window host does not work on Pharo 15 (see [PATCHES.md](PATCHES.md)), so Bloc must be v3.1.1 or later. If a load is stopped while Alexandrie downloads its test fonts, the next one fails with `FileExists`: delete `pharo-local/iceberg/pharo-graphics/Alexandrie/tests/fonts/downloaded` and load again.
