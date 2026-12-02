"
I test FSApplication on a data folder in memory. One test opens and closes the real window, to check that nothing keeps running or listening afterwards.
"
Class {
	#name : 'FSApplicationTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'application'
	],
	#category : 'FinancesSimulator-UI-Tests-Application',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Application'
}

{ #category : 'helpers' }
FSApplicationTest >> runningProcesses [

	^ (Process allSubInstances reject: [ :each | each isTerminated ]) asIdentitySet
]

{ #category : 'helpers' }
FSApplicationTest >> saveFinancesWithAnAccount [

	| finances |
	finances := FSFinances new.
	finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 2000)).
	(FSStore inFolder: folder) save: finances
]

{ #category : 'helpers' }
FSApplicationTest >> savedAccountNames [

	^ (FSStore inFolder: folder) load accounts collect: [ :each | each name ]
]

{ #category : 'running' }
FSApplicationTest >> setUp [

	super setUp.
	folder := FileSystem memory root / 'data'.
	application := FSApplication onFolder: folder
]

{ #category : 'tests' }
FSApplicationTest >> testDefaultFolderIsInDocuments [

	self assert: FSApplication defaultFolder equals: FileLocator documents / 'FinancesSimulator-data'
]

{ #category : 'tests' }
FSApplicationTest >> testExportsGoToTheDataFolder [

	self assert: application dataFolder equals: folder.
	self assert: application exportFolder equals: folder / 'export'
]

{ #category : 'tests' }
FSApplicationTest >> testOpenAndCloseLeaveNothingBehind [
	"Other processes of the image may end meanwhile; none may be left that was not running before"

	| processes finances |
	self saveFinancesWithAnAccount.
	processes := self runningProcesses.
	[
		application run.
		finances := application finances.
		self assert: (finances accounts collect: [ :each | each name ]) equals: #( 'BISA' ).
		self assert: application windows size equals: 1.
		finances addAccount: (FSAccount named: 'Cash' openingBalance: (FSMoney bob: 0)).
		self assert: self savedAccountNames equals: #( 'BISA' 'Cash' ) ] ensure: [ application closeAllWindows ].
	self deny: finances hasListeners.
	finances addAccount: (FSAccount named: 'Card' openingBalance: (FSMoney bob: 0)).
	self assert: self savedAccountNames equals: #( 'BISA' 'Cash' ).
	self assert: (self runningProcesses allSatisfy: [ :each | processes includes: each ])
]

{ #category : 'tests' }
FSApplicationTest >> testSavesInItsFolder [

	self assert: application savesData.
	self assert: application storageDescription equals: 'Your data is saved in /data'
]

{ #category : 'tests' }
FSApplicationTest >> testWorldMenuOpensTheAppAndTheDemo [

	| menu labels |
	menu := (PragmaMenuBuilder pragmaKeyword: 'worldMenu' model: nil) menuSpec.
	labels := ((menu items detect: [ :each | each label = 'FinancesSimulator' ]) subMenu items collect: [ :each | each label ])
		          asArray.
	self assert: labels equals: #( 'Open' 'Open the demo (made-up data)' )
]
