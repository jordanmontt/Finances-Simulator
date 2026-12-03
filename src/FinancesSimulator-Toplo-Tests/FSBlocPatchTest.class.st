"
I check that the Bloc our patches are for is still the one loaded. See docs/PATCHES.md.
"
Class {
	#name : 'FSBlocPatchTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Toplo-Tests-Patches',
	#package : 'FinancesSimulator-Toplo-Tests',
	#tag : 'Patches'
}

{ #category : 'tests' }
FSBlocPatchTest >> testPatchesAreForTheLoadedBloc [
	"Bloc v3.1.1 sends the deprecated notEmpty in BlElement>>#hasChildren, BlSpace>>#hasDirtyElements, BlStrokeStyle>>#isDashed, BlElementBoundsUpdater>>#hasChanges and three BlInfiniteDataSourceManager>>#onItemRange... methods (checked on 2026-12-02). When this fails, Bloc has changed: check whether it still does, then remove the patches or move this version"

	self assert: (IceRepository repositoryNamed: 'Bloc') head description equals: 'v3.1.1'
]
