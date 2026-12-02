# Patches

Every place where FinancesSimulator works around a bug in Pharo, Spec, Bloc or Toplo. Each entry says what is wrong, where our patch is, the test that shows the bug still exists, and what to remove once it is fixed. The bug itself is also logged in `~/.agents/upstream-issues.md`.

## Bloc sends the deprecated `notEmpty`

**What is wrong.** Pharo 15 deprecates `Collection>>#notEmpty`. Bloc v3.1.1 still sends it in three methods:

- `BlElement>>#hasChildren`, while laying out any element;
- `BlSpace>>#hasDirtyElements`, on every pulse of a space;
- `BlStrokeStyle>>#isDashed`, whenever a stroke is drawn, such as a chart's grid.

Each send writes a deprecation warning to the Transcript, dozens a second while a chart is shown. In a test, the deprecation is an error: every test that hovers a Bloc Plotter chart failed.

**Our patch.** The package `FinancesSimulator-Patches` overrides the three methods to send `isNotEmpty`. Each method has a `PATCH:` comment.

**Its test.** `FSBlocPatchTest>>#testPatchesAreForTheLoadedBloc` checks that the loaded Bloc is still v3.1.1. When Bloc is updated, it fails: check whether the new Bloc still sends `notEmpty` in these methods. Loading another Bloc puts its own methods back over the patch: reload `FinancesSimulator-Patches` afterwards.

**To remove it.** Once Bloc sends `isNotEmpty`, remove the three methods from `FinancesSimulator-Patches`, then reload Bloc so that it has its own versions again. Delete this entry and the test.

## Not patched

Bloc v3.1.0's SDL2 window host reads `EventLoopProcess`, a variable Pharo 15 no longer has, so no Bloc window could open outside the Pharo world. Bloc v3.1.1 fixed it; the app needs v3.1.1 or later (see [REBUILD.md](REBUILD.md)).


Spec's Morphic boxes give rows no height inside a box that does not expand (see the upstream list). The pages do not need a patch: they keep their form rows as direct children of the page. `FSExchangePresenter>>#defaultLayout` says so.
