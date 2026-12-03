# Patches

Every place where FinancesSimulator works around a bug in Pharo, Spec, Bloc or Toplo. Each entry says what is wrong, where our patch is, the test that shows the bug still exists, and what to remove once it is fixed. The bug itself is also logged in `~/.agents/upstream-issues.md`.

## Bloc and Toplo send the deprecated `notEmpty`

**What is wrong.** Pharo 15 deprecates `Collection>>#notEmpty`. Bloc v3.1.1 still sends it in seven methods, and Toplo v0.12.1 in one:

- `BlElement>>#hasChildren`, while laying out any element;
- `BlSpace>>#hasDirtyElements`, on every pulse of a space;
- `BlStrokeStyle>>#isDashed`, whenever a stroke is drawn, such as a chart's grid;
- `BlElementBoundsUpdater>>#hasChanges`, while a window lays its elements out;
- `BlInfiniteDataSourceManager>>#onItemRangeInserted:itemCount:`, `#onItemRangeRemoved:itemCount:` and `#onItemRangeChanged:itemCount:`, every time the data of a list changes;
- Toplo's `TToPostponedCommandManager>>#hasFinalStepCommand`, while a list is shown.

Each send writes a deprecation warning to the Transcript, dozens a second while a chart or a list is shown. In a test, the deprecation is an error: every test that hovers a Bloc Plotter chart, or opens a window with a list, failed.

**Our patch.** The package `FinancesSimulator-Patches` overrides the eight methods to send `isNotEmpty`. Each method has a `PATCH:` comment.

**Its tests.** `FSBlocPatchTest>>#testPatchesAreForTheLoadedBloc` and `FSToploPatchTest>>#testPatchesAreForTheLoadedToplo` check that the loaded Bloc is still v3.1.1 and Toplo v0.12.1. When one is updated, its test fails: check whether the new version still sends `notEmpty` in these methods. Loading another Bloc or Toplo puts its own methods back over the patch: reload `FinancesSimulator-Patches` afterwards.

**To remove it.** Once Bloc and Toplo send `isNotEmpty`, remove the methods from `FinancesSimulator-Patches`, then reload Bloc and Toplo so that they have their own versions again. Delete this entry and the tests.

## Every Toplo select starts a process that never stops

**What is wrong.** In Toplo v0.12.1, each `ToSingleSelectElement` forks a "ToObservableCollectionFilterApplier filter process" when it is made, for filtering its options as one types, even when it cannot be filtered. Only uninstalling the select's sieve stops it, and Toplo never does that, so closing the window leaves one blocked process per select until the next garbage collection. The test that opening and closing the app leaves no process failed. (Toplo's `ToSelectPopupWindowManager>>#onUninstalledIn:` installs the sieve where it seems to mean to uninstall it.)

**Our patch.** `FSPage>>#stopFilterOf:` uninstalls the sieve of a select (`select sieve onUninstalledIn: select popupListElement`), which terminates the process. It has a `PATCH:` comment. The pages call it from `#stopListening`, when the window closes, for each of their selects: the filters of `FSMovementsPage`, the currency of `FSExchangePage` and `FSPlanPage`, the term of `FSLoanPage`, and the two currencies of `FSSettingsPage`. Toplo could not be patched cleanly: starting the process only when a pattern is typed needs a new slot in its class.

**Its test.** `FSToploPatchTest>>#testASelectStillStartsAFilterProcess` checks that a new select still starts the process. It fails once Toplo stops doing so.

**To remove it.** Remove `FSPage>>#stopFilterOf:` and its senders in the pages' `#stopListening` (keep `super stopListening`), and delete this entry and the test.

## Toplo's multi-line labels never break their lines

**What is wrong.** In Toplo v0.12.1, `ToLabel>>#beMultiLine` gives the label a `ToLabelMultiLineInnerElement`. It cuts each line into words and lays them out with a flow layout, which would put them on the next line at the edge, but it makes itself and its lines as wide as their content (`fitContent`), so the edge is never reached: a long text stays on one line and is cut at the label's edge, even when the label matches its parent's width. Only line breaks typed in the text start a new line. Hints, explanations and the Loan page's sources were cut in half.

**Our patch.** `FSWrappingLabelInnerElement`, a subclass of Toplo's inner element, makes itself and each of its lines as wide as the label. `FSLabel>>#beWrapped` gives a label one, through Toplo's own `#innerElement:`. Its class comment has a `PATCH:` note.

**Its test.** `FSToploPatchTest>>#testAMultiLineLabelStillDoesNotBreakItsLines` checks that the text of a Toplo multi-line label in a 200-pixel column is still wider than the column. It fails once Toplo breaks the lines. `FSLabelTest>>#testALongTextBreaksIntoLinesWithinItsWidth` checks our label does.

**To remove it.** Make `FSLabel>>#beWrapped` send `beMultiLine` and `hMatchParent`, delete `FSWrappingLabelInnerElement`, this entry and the patch test.

## Pharo-SQLite3 cannot read text on Pharo 15

**What is wrong.** Pharo-SQLite3 v2.2.8 reads a text column with `SQLite3Library>>#stringFrom:at:`, which only its packages for older Pharos define: its baseline loads `SQLite3-Pharo9` for Pharo 9 to 13, and nothing for Pharo 14 or 15. On Pharo 15 every query that answers text fails with `MessageNotUnderstood: SQLite3Library>>#stringFrom:at:`, so no Money Manager backup could be read.

**Our patch.** `FinancesSimulator-Patches` defines `SQLite3Library>>#stringFrom:at:` as `SQLite3-Pharo9` does: since Pharo 9, FFI decodes a `String` result from UTF-8. It has a `PATCH:` comment.

**Its tests.** `FSSQLite3PatchTest>>#testSQLite3StillLoadsNoTextReadingOnThisPharo` checks that `SQLite3-Pharo9` is still not loaded; it fails once Pharo-SQLite3's baseline covers this Pharo. `FSSQLite3PatchTest>>#testTextIsReadAsTyped` checks text with accents and emoji comes back as written.

**To remove it.** Remove the method from `FinancesSimulator-Patches`, and SQLite3 from the package's requirements in the baseline if nothing else needs it. Delete this entry and the patch test.

## Not patched

Bloc v3.1.0's SDL2 window host reads `EventLoopProcess`, a variable Pharo 15 no longer has, so no Bloc window could open outside the Pharo world. Bloc v3.1.1 fixed it; the app needs v3.1.1 or later (see [REBUILD.md](REBUILD.md)).

