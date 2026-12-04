Class {
	#name : 'FSSettingsPageTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'settings',
		'application'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'helpers' }
FSSettingsPageTest >> addAccountNamed: aName openingBalance: aBalance [

	self inWindow: [
		settings typeAccountName: aName openingBalance: aBalance.
		settings pressAddAccount ]
]

{ #category : 'helpers' }
FSSettingsPageTest >> addRateOn: aDate value: aValue [

	self inWindow: [
		settings typeRateDate: aDate value: aValue.
		settings pressAddRate ]
]

{ #category : 'running' }
FSSettingsPageTest >> setUp [

	super setUp.
	application := FSToploApplication onFolder: FileSystem memory root / 'data'.
	settings := FSSettingsPage on: finances in: application.
	self showInWindow: settings
]

{ #category : 'running' }
FSSettingsPageTest >> tearDown [

	self closeWindowOf: settings.
	super tearDown
]

{ #category : 'tests' }
FSSettingsPageTest >> testARateInEuros [

	self inWindow: [ settings selectRateCurrencyNamed: 'EUR' ].
	self addRateOn: '15/01/2027' value: '12,80'.
	self assert: (settings rateCellsOf: settings rateRows last) second equals: '1 EUR = 12.80 BOB'
]

{ #category : 'tests' }
FSSettingsPageTest >> testAccountNeedsANewName [

	self addAccountNamed: 'BISA' openingBalance: '0'.
	self assert: settings accountMessageText equals: 'There is already an account named BISA'.
	self assert: settings accountMessageIsAnError.
	self addAccountNamed: '  ' openingBalance: '0'.
	self assert: settings accountMessageText equals: 'Give the account a name'.
	self assert: finances accounts size equals: 2
]

{ #category : 'tests' }
FSSettingsPageTest >> testAddARate [

	self addRateOn: '15/01/2027' value: '11,72'.
	self assert: (settings rateCellsOf: settings rateRows last) equals: #( '15 Jan 2027' '1 USD = 11.72 BOB' ).
	self assert: settings rateMessageText equals: 'Rate of 15 Jan 2027 added.'.
	self deny: settings rateMessageIsAnError
]

{ #category : 'tests' }
FSSettingsPageTest >> testAddAnAccount [

	self inWindow: [ settings selectAccountCurrencyNamed: 'USD' ].
	self addAccountNamed: ' Cash ' openingBalance: '350'.
	self assert: (settings accountCellsOf: settings accountRows last) equals: #( 'Cash' '350.00 USD' '350.00 USD' ).
	self assert: settings accountMessageText equals: 'Account Cash added.'.
	self deny: settings accountMessageIsAnError.
	self assert: settings accountTexts equals: #( '' '' )
]

{ #category : 'tests' }
FSSettingsPageTest >> testExportToCsv [

	self inWindow: [ settings pressExport ].
	self assert: (application exportFolder / 'movements.csv') exists.
	self assert: settings exportMessageText equals: 'Exported to /data/export'.
	self deny: settings exportMessageIsAnError
]

{ #category : 'tests' }
FSSettingsPageTest >> testInvalidRateShowsWhy [

	self addRateOn: '15/01/2027' value: 'high'.
	self assert: settings rateMessageText equals: '"high" is not a number'.
	self assert: settings rateMessageIsAnError.
	self assert: finances rates size equals: 1
]

{ #category : 'tests' }
FSSettingsPageTest >> testOnlyAnAccountWithoutMovementsCanBeRemoved [

	self deny: settings canRemoveAccount.
	self assert: settings removeAccountHint equals: 'Only an account no movement uses can be removed.'.
	self inWindow: [ settings selectAccountAt: 1 ].
	self deny: settings canRemoveAccount.
	self inWindow: [ settings selectAccountAt: 2 ].
	self assert: settings canRemoveAccount.
	self inWindow: [ settings pressRemoveAccount ].
	self assert: (finances accounts collect: [ :each | each name ]) equals: #( 'BISA' )
]

{ #category : 'tests' }
FSSettingsPageTest >> testRateMustBeMoreThanZero [

	self addRateOn: '15/01/2027' value: '0'.
	self assert: settings rateMessageText equals: 'A rate must be more than zero'.
	self assert: finances rates size equals: 1
]

{ #category : 'tests' }
FSSettingsPageTest >> testRemoveTheSelectedRate [

	self deny: settings canRemoveRate.
	self inWindow: [ settings selectRateAt: 1 ].
	self assert: settings canRemoveRate.
	self inWindow: [ settings pressRemoveRate ].
	self assert: finances rates isEmpty.
	self deny: settings canRemoveRate
]

{ #category : 'tests' }
FSSettingsPageTest >> testRemovingTheLastAccountOfTheListRedrawsWithoutError [
	"The page redraws while the finances announce the change: an error there would not reach the test, so it is caught here"

	| error |
	self inWindow: [ settings selectAccountAt: 2 ].
	self inWindow: [
		[ settings removeSelectedAccount ]
			on: Error
			do: [ :each | error := each ] ].
	self assert: error isNil.
	self deny: settings canRemoveAccount
]

{ #category : 'tests' }
FSSettingsPageTest >> testSaysUpToWhichDayTheBcbRatesGo [

	| demo |
	self assert: settings ratesStatus equals: 'No BCB rates yet'.
	demo := FSSettingsPage on: finances in: FSToploDemoApplication new.
	[ self assert: demo ratesStatus equals: 'The demo makes its rates up' ] ensure: [ demo stopListening ]
]

{ #category : 'tests' }
FSSettingsPageTest >> testShowsTheAccounts [
	"The amounts say the currency"

	self assert: settings accountRows size equals: 2.
	self assert: settings listedAccountCount equals: 2.
	self assert: (settings accountCellsOf: settings accountRows first) equals: #( 'BISA' '2,000.00 BOB' '128,484.00 BOB' ).
	self assert: (settings accountCellsOf: settings accountRows second) equals: #( 'Euros' '1,500.00 EUR' '1,500.00 EUR' )
]

{ #category : 'tests' }
FSSettingsPageTest >> testShowsTheRates [

	self assert: settings rateRows size equals: 1.
	self assert: (settings rateCellsOf: settings rateRows first) equals: #( '30 Nov 2026' '1 USD = 11.70 BOB' )
]

{ #category : 'tests' }
FSSettingsPageTest >> testShowsWhereTheDataIsSaved [

	self assert: settings folderText equals: 'Your data is saved in /data'
]

{ #category : 'tests' }
FSSettingsPageTest >> testStoppingEndsTheProcessesOfTheCurrencySelects [

	| before page |
	before := Process allProcesses count: [ :each | each isTerminated not ].
	page := FSSettingsPage on: finances in: application.
	page stopListening.
	self assert: (Process allProcesses count: [ :each | each isTerminated not ]) equals: before
]

{ #category : 'tests' }
FSSettingsPageTest >> testTheDemoSavesNothing [

	| demo |
	demo := FSSettingsPage on: finances in: FSToploDemoApplication new.
	[
		self assert: demo folderText equals: 'Demo: made-up data, nothing is saved'.
		self deny: demo canExport.
		self assert: settings canExport ] ensure: [ demo stopListening ]
]
