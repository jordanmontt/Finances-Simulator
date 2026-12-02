"
I check that the Bloc our patches are for is still the one loaded. See docs/PATCHES.md.
"
Class {
	#name : 'FSBlocPatchTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-UI-Tests-Patches',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Patches'
}

{ #category : 'tests' }
FSBlocPatchTest >> testPatchesAreForTheLoadedBloc [
	"Bloc v3.1.1 sends the deprecated notEmpty in BlElement>>#hasChildren, BlSpace>>#hasDirtyElements and BlStrokeStyle>>#isDashed (checked on 2026-12-02). When this fails, Bloc has changed: check whether it still does, then remove the patches or move this version"

	self assert: (IceRepository repositoryNamed: 'Bloc') head description equals: 'v3.1.1'
]
