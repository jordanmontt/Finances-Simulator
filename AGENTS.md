# FinancesSimulator

A personal finance app in Pharo: how much I spend, how much I save, how much the bank keeps when it changes my euros, and how much I will have when my contract ends. See [README.md](README.md) for what it does and [docs/MODEL.md](docs/MODEL.md) for the rules the numbers follow.

## Language

Code, tests, docs, commit messages and the app's UI texts are in English. The user's own data (Money Manager categories, notes) stays as they wrote it.

## Architecture

- `FinancesSimulator-Model` never knows the UI. It announces `FSFinancesChanged` after every change; the UI and the store subscribe.
- `FinancesSimulator-UI` uses only the Spec API, on the Morphic backend for now. No Morphic classes or calls: moving to the Bloc/Toplo backend should be a backend switch. Bloc is used through `SpBlocPresenter` in two places, the places to revisit then: the charts (Bloc Plotter, `FSChartsPresenter`) and the goal bars (`FSGoalPresenter`). The look (`FSApplication>>#styleSheetData`) is a stylesheet of the Morphic backend; another backend needs its own. See [docs/UI.md](docs/UI.md#look).
- Private data never goes into this repository. It lives in `~/Documents/FinancesSimulator-data/` (configurable): `data.ston`, `import/`, `export/`.
- Classes use the `FS` prefix.

## Tests

- Test first (TDD), always.
- The model has unit tests (`FinancesSimulator-Model-Tests`) and acceptance tests (`FinancesSimulator-Model-AcceptanceTests`): full stories through the public API of `FSFinances`, with a fixed "today" (`FSFixedClock`).
- The UI has tests (`FinancesSimulator-UI-Tests`) that drive presenters without opening windows and check the data given to charts, not pixels, plus one test that opens and closes the app and checks no process is left. No UI acceptance tests.
- Tests use no network, no real data and no global state.

## Workflow (this project only)

- Work through Pharo MCP (the `pharo` skill). Do not open the Obscure Code Reviewer unless the user asks.
- When all tests are green at the end of a step: commit with `repository_commit` and save the image, without asking. Push only when the user says so.
- Ask before loading a dependency that is not in the image, and verify its refs.
- A sub-goal is improving Pharo, Spec, Bloc and Toplo. When something in them fails:
  - log the bug in `~/.agents/upstream-issues.md`, saying only what is wrong and that FinancesSimulator patched it;
  - patching is allowed without stopping. Document every patch in [docs/PATCHES.md](docs/PATCHES.md). Patches that change framework classes go in the `FinancesSimulator-Patches` package; patches inside our own code carry a `PATCH:` comment;
  - each patch has a test that checks the framework bug still exists, so it fails once the bug is fixed and the patch can go.

## Rebuilding the image

See [docs/REBUILD.md](docs/REBUILD.md).
