"
I check that the demo opens on made-up data and keeps nothing once closed.
"
Class {
	#name : 'FSDemoApplicationTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-UI-Tests-Application',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Application'
}

{ #category : 'tests' }
FSDemoApplicationTest >> testEveryOpeningStartsAfresh [

	| demo first |
	demo := FSDemoApplication new.
	[
		demo run.
		first := demo finances.
		first addAccount: (FSAccount named: 'Typed in the demo' openingBalance: (FSMoney bob: 0)) ] ensure: [ demo closeAllWindows ].
	[
		demo run.
		self deny: demo finances == first.
		self deny: (demo finances hasAccountNamed: 'Typed in the demo') ] ensure: [ demo closeAllWindows ]
]

{ #category : 'tests' }
FSDemoApplicationTest >> testOpenAndCloseKeepNothing [
	"Other processes of the image may end meanwhile; none may be left that was not running before"

	| demo processes finances |
	processes := (Process allSubInstances reject: [ :each | each isTerminated ]) asIdentitySet.
	demo := FSDemoApplication new.
	[
		demo run.
		finances := demo finances.
		self deny: finances movements isEmpty.
		self assert: demo windows anyOne title equals: 'FinancesSimulator (demo, made-up data)' ] ensure: [ demo closeAllWindows ].
	self deny: finances hasListeners.
	self assert: demo finances movements isEmpty.
	self assert: ((Process allSubInstances reject: [ :each | each isTerminated ]) allSatisfy: [ :each | processes includes: each ])
]

{ #category : 'tests' }
FSDemoApplicationTest >> testSavesNothing [

	| demo |
	demo := FSDemoApplication new.
	self deny: demo savesData.
	self assert: demo storageDescription equals: 'Demo: made-up data, nothing is saved'
]
