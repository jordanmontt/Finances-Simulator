"
I help the tests that open and close real windows check that nothing keeps running afterwards.

The Bloc parts of a page (the charts, the goal bars) run in an embedded host whose pulse loop stops on its next pulse after the window closes, a few milliseconds later: I wait for it, up to two seconds.
"
Class {
	#name : 'FSWindowTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-UI-Tests-Application',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Application'
}

{ #category : 'testing' }
FSWindowTest class >> isAbstract [

	^ self == FSWindowTest
]

{ #category : 'asserting' }
FSWindowTest >> assertNoProcessLeftSince: processes [
	"Other processes of the image may end meanwhile; none may be left that was not running before"

	| deadline |
	deadline := Time millisecondClockValue + 2000.
	[ (self newProcessesSince: processes) isNotEmpty and: [ Time millisecondClockValue < deadline ] ] whileTrue: [
		(Delay forMilliseconds: 20) wait ].
	self
		assert: (self newProcessesSince: processes) isEmpty
		description: [ 'Left running: ' , ((self newProcessesSince: processes) collect: [ :each | each name ]) asArray printString ]
]

{ #category : 'helpers' }
FSWindowTest >> newProcessesSince: processes [

	^ self runningProcesses reject: [ :each | processes includes: each ]
]

{ #category : 'helpers' }
FSWindowTest >> runningProcesses [

	^ (Process allSubInstances reject: [ :each | each isTerminated ]) asIdentitySet
]
