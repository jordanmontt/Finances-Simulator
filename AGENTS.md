# FinancesSimulator

A personal finance app in Pharo: how much I spend, how much I save, how much the bank keeps when it changes my euros, and how much I will have when my contract ends. See [README.md](README.md) for what it does and [docs/MODEL.md](docs/MODEL.md) for the rules the numbers follow.

## Language

Code, tests, docs, commit messages and the app's UI texts are in English. The user's own data (Money Manager categories, notes) stays as they wrote it.

## Architecture

- `FinancesSimulator-Model` never knows the UI. It announces `FSFinancesChanged` after every change; the UI and the store subscribe.
- The app has moved from Spec to Toplo: every page is in `FinancesSimulator-Toplo`, the new app (`FSToploApplication`): Toplo widgets and Bloc elements, no Spec and no Morphic. Its pages are `FSPage` subclasses listed in `FSMainElement class>>#pageClasses`, each made with `on:in:` (the finances and the application, which only Settings uses). Its look is a Toplo theme, `FSTheme` (the app's colours as tokens), read by the skins of the app's elements (`FSLabelSkin`, `FSCardSkin`, ...): set colours through tokens and skins, not on the elements. Charts are Bloc Plotter in `FSBarChartElement`.
- `FinancesSimulator-UI` is the Spec app (Morphic backend), kept until the Toplo app replaces it; then it goes. Do not add features to it. Spec-Toplo was not used: it has no release for Bloc 3.1. See [docs/UI.md](docs/UI.md#look).
- Private data never goes into this repository. It lives in `~/Documents/FinancesSimulator-data/` (configurable): `data.ston`, `import/`, `export/`.
- Classes use the `FS` prefix.

## Tests

- Test first (TDD), always.
- The model has unit tests (`FinancesSimulator-Model-Tests`) and acceptance tests (`FinancesSimulator-Model-AcceptanceTests`): full stories through the public API of `FSFinances`, with a fixed "today" (`FSFixedClock`).
- The UI has tests (`FinancesSimulator-UI-Tests` for Spec, `FinancesSimulator-Toplo-Tests` for Toplo) that drive pages without opening windows and check the data given to charts, not pixels, plus one test per app that opens and closes it and checks no process is left. Toplo tests that need a window or a real click use Bloc's headless host (`FSPageTest>>#showInWindow:`), and do every action in the window's own process (`#inWindow:`, Bloc's `deferAndSettle:`): done from the test's process, it races with the drawing and fails now and then. They close it with `#closeWindowOf:`, which stops the page in that process too. An error while a page redraws after a change of the finances is raised in a process the announcer forks: it opens a debugger and the test still passes, so a test of a redraw catches the error itself (see `FSSettingsPageTest>>#testRemovingTheLastAccountOfTheListRedrawsWithoutError`), and no debugger may be left after a run. No UI acceptance tests.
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
