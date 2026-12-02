"
I check our patches of Toplo, and that the Toplo they are for is still the one loaded. See docs/PATCHES.md.
"
Class {
	#name : 'FSToploPatchTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Toplo-Tests-Patches',
	#package : 'FinancesSimulator-Toplo-Tests',
	#tag : 'Patches'
}

{ #category : 'helpers' }
FSToploPatchTest >> filterProcesses [

	^ Process allProcesses select: [ :each |
		  each isTerminated not and: [ each name = 'ToObservableCollectionFilterApplier filter process' ] ]
]

{ #category : 'tests' }
FSToploPatchTest >> testASelectStillStartsAFilterProcess [
	"Toplo v0.12.1 forks a filter process for every select, even one that cannot be filtered, and never stops it: FSMovementsPage>>#stopListening uninstalls the filters. When this fails, Toplo no longer does it: remove that patch and this test"

	| before select |
	before := self filterProcesses size.
	select := ToSingleSelectElement new.
	[ self assert: self filterProcesses size equals: before + 1 ] ensure: [ select sieve onUninstalledIn: select popupListElement ].
	self assert: self filterProcesses size equals: before
]

{ #category : 'tests' }
FSToploPatchTest >> testPatchesAreForTheLoadedToplo [
	"Toplo v0.12.1 sends the deprecated notEmpty in TToPostponedCommandManager>>#hasFinalStepCommand (checked on 2026-12-02). When this fails, Toplo has changed: check whether it still does, then remove the patch or move this version"

	self assert: (IceRepository repositoryNamed: 'Toplo') head description equals: 'v0.12.1'
]
