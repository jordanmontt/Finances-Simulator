"
I test the Toplo app: it opens on its data folder, saves while its window is open, and leaves nothing running once closed. Its window opens on a headless Bloc host, so no window shows during the tests.
"
Class {
	#name : 'FSToploApplicationTest',
	#superclass : 'FSWindowTest',
	#instVars : [
		'folder',
		'application'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'tests' }
FSToploApplicationTest >> ratesFile: aString [

	folder ensureCreateDirectory.
	folder / 'bcb-rates.csv' writeStreamDo: [ :stream | stream nextPutAll: aString ]
]

{ #category : 'tests' }
FSToploApplicationTest >> saveFinancesWithAnAccount [

	| finances |
	finances := FSFinances new.
	finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 2000)).
	(FSStore inFolder: folder) save: finances
]

{ #category : 'tests' }
FSToploApplicationTest >> savedAccountNames [

	^ (FSStore inFolder: folder) load accounts collect: [ :each | each name ]
]

{ #category : 'tests' }
FSToploApplicationTest >> setUp [

	super setUp.
	folder := FileSystem memory root / 'data'.
	application := (FSToploApplication onFolder: folder)
		               host: BlHeadlessHost default;
		               ratesDownload: FSBcbRatesDownloadStub offline;
		               yourself
]

{ #category : 'tests' }
FSToploApplicationTest >> tearDown [

	application close.
	super tearDown
]

{ #category : 'tests' }
FSToploApplicationTest >> testClosingStopsTheDownload [

	| processes waiting |
	self saveFinancesWithAnAccount.
	waiting := Semaphore new.
	application ratesDownload: (FSBcbRatesDownloadStub answering: [
		 waiting wait.
		 'date,currency,bob_per_unit
' ]).
	processes := self runningProcesses.
	[
		application run.
		self waitFor: [ application isOpen ] ] ensure: [ application close ].
	self waitFor: [ application isOpen not ].
	self assertNoProcessLeftSince: processes
]

{ #category : 'tests' }
FSToploApplicationTest >> testOpenAndCloseLeaveNothingBehind [

	| processes finances |
	self saveFinancesWithAnAccount.
	processes := self runningProcesses.
	[
		application run.
		finances := application finances.
		self assert: (finances accounts collect: [ :each | each name ]) equals: #( 'BISA' ).
		self waitFor: [ application isOpen ].
		application inWindow: [ finances addAccount: (FSAccount named: 'Cash' openingBalance: (FSMoney bob: 0)) ].
		self assert: self savedAccountNames equals: #( 'BISA' 'Cash' ) ] ensure: [ application close ].
	self waitFor: [ application isOpen not ].
	self waitFor: [ finances hasListeners not ].
	finances addAccount: (FSAccount named: 'Card' openingBalance: (FSMoney bob: 0)).
	self assert: self savedAccountNames equals: #( 'BISA' 'Cash' ).
	self assertNoProcessLeftSince: processes
]

{ #category : 'tests' }
FSToploApplicationTest >> testOpeningDownloadsTheNewRatesAndKeepsThem [

	| csv |
	self saveFinancesWithAnAccount.
	self ratesFile: 'date,currency,bob_per_unit
2026-12-01,USD,11.91
'.
	csv := 'date,currency,bob_per_unit
2026-12-01,USD,11.91
2026-12-03,USD,12.03
'.
	application ratesDownload: (FSBcbRatesDownloadStub answering: [ csv ]).
	[
		application run.
		self waitFor: [ application ratesDescription = 'BCB rates up to 3 Dec 2026' ].
		self assert: (folder / 'bcb-rates.csv') contents equals: csv.
		self assert: (application finances netWorthIn: FSCurrency usd) equals: (FSMoney usd: 2000 / 12.03s2) ] ensure: [
		application close ]
]

{ #category : 'tests' }
FSToploApplicationTest >> testOpeningUsesTheRatesDownloadedBefore [

	self saveFinancesWithAnAccount.
	self ratesFile: 'date,currency,bob_per_unit
2026-12-01,USD,11.91
'.
	[
		application run.
		self assert: (application finances netWorthIn: FSCurrency usd) equals: (FSMoney usd: 2000 / 11.91s2).
		self waitFor: [ application ratesDescription includesSubstring: 'No connection' ].
		self assert: application ratesDescription equals: 'BCB rates up to 1 Dec 2026. They could not be updated: No connection' ]
		ensure: [ application close ]
]

{ #category : 'tests' }
FSToploApplicationTest >> testSaysWhereTheDataIsSaved [

	self assert: application storageDescription equals: 'Your data is saved in /data'.
	self assert: application exportFolder equals: folder / 'export'
]

{ #category : 'tests' }
FSToploApplicationTest >> testTheDemoMakesItsDataUpAndForgetsIt [

	| finances |
	application := FSToploDemoApplication new
		               host: BlHeadlessHost default;
		               yourself.
	self assert: application windowTitle equals: 'FinancesSimulator (demo, made-up data)'.
	self deny: application savesData.
	application run.
	finances := application finances.
	self assert: finances movements isNotEmpty.
	self waitFor: [ application isOpen ].
	application close.
	self waitFor: [ finances hasListeners not ].
	self assert: application finances movements isEmpty
]

{ #category : 'tests' }
FSToploApplicationTest >> testTheDemoSaysItSavesNothing [

	self assert: FSToploDemoApplication new storageDescription equals: 'Demo: made-up data, nothing is saved'
]

{ #category : 'tests' }
FSToploApplicationTest >> testTheWindowSaysWhatItShows [

	self assert: application windowTitle equals: 'FinancesSimulator'.
	self assert: application savesData
]

{ #category : 'tests' }
FSToploApplicationTest >> testWithoutRatesItSaysSo [

	self saveFinancesWithAnAccount.
	[
		application run.
		self waitFor: [ application ratesDescription includesSubstring: 'No connection' ].
		self assert: application ratesDescription equals: 'No BCB rates yet. They could not be downloaded: No connection' ] ensure: [
		application close ]
]

{ #category : 'tests' }
FSToploApplicationTest >> testWorldMenuOpensTheAppAndTheDemo [

	| menu labels |
	menu := (PragmaMenuBuilder pragmaKeyword: 'worldMenu' model: nil) menuSpec.
	labels := ((menu items detect: [ :each | each label = 'FinancesSimulator' ]) subMenu items collect: [ :each | each label ])
		          asArray.
	self assert: labels equals: #( 'Open' 'Open the demo (made-up data)' )
]

{ #category : 'tests' }
FSToploApplicationTest >> waitFor: aBlock [
	"Bloc opens and closes windows in its host's process: wait for it, up to two seconds"

	| deadline |
	deadline := Time millisecondClockValue + 2000.
	[ aBlock value not and: [ Time millisecondClockValue < deadline ] ] whileTrue: [ (Delay forMilliseconds: 20) wait ].
	self assert: aBlock value
]
