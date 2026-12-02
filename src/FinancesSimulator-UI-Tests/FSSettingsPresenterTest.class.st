"
I test the Settings page.
"
Class {
	#name : 'FSSettingsPresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'settings'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSSettingsPresenterTest >> setUp [

	super setUp.
	settings := self presenterOn: FSSettingsPresenter
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testAccountNeedsANewName [

	settings typeAccountName: 'BISA' openingBalance: '0'.
	settings pressAddAccount.
	self assert: settings messageText equals: 'There is already an account named BISA'.
	self assert: settings messageIsError.
	settings typeAccountName: '  ' openingBalance: '0'.
	settings pressAddAccount.
	self assert: settings messageText equals: 'Give the account a name'.
	self assert: finances accounts size equals: 2
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testAddARate [

	settings typeRateDate: '15/01/2027' value: '11,72'.
	settings pressAddRate.
	self assert: (settings rateCellsOf: settings rateRows last) equals: #( '15 Jan 2027' '1 USD = 11.72 BOB' ).
	self assert: settings messageText equals: ''
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testAddAnAccount [

	settings selectAccountCurrencyNamed: 'USD'.
	settings typeAccountName: ' Cash ' openingBalance: '350'.
	settings pressAddAccount.
	self assert: (settings accountCellsOf: settings accountRows last) equals: #( 'Cash' '350.00 USD' '350.00 USD' ).
	self assert: settings messageText equals: ''
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testExportToCsv [

	settings pressExport.
	self assert: (application exportFolder / 'movements.csv') exists.
	self assert: settings messageText equals: 'Exported to /data/export'.
	self deny: settings messageIsError
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testInvalidRateShowsWhy [

	settings typeRateDate: '15/01/2027' value: 'high'.
	settings pressAddRate.
	self assert: settings messageText equals: '"high" is not a number'.
	self assert: finances rates size equals: 1
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testOnlyAnAccountWithoutMovementsCanBeRemoved [

	self deny: settings canRemoveAccount.
	settings selectAccountAt: 1.
	self deny: settings canRemoveAccount.
	settings selectAccountAt: 2.
	self assert: settings canRemoveAccount.
	settings pressRemoveAccount.
	self assert: (finances accounts collect: [ :each | each name ]) equals: #( 'BISA' )
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testRateMustBeMoreThanZero [

	settings typeRateDate: '15/01/2027' value: '0'.
	settings pressAddRate.
	self assert: settings messageText equals: 'A rate must be more than zero'.
	self assert: finances rates size equals: 1
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testRemoveTheSelectedRate [

	self deny: settings canRemoveRate.
	settings selectRateAt: 1.
	settings pressRemoveRate.
	self assert: finances rates isEmpty
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testShowsTheAccounts [
	"The amounts say the currency"

	self assert: settings accountRows size equals: 2.
	self assert: (settings accountCellsOf: settings accountRows first) equals: #( 'BISA' '2,000.00 BOB' '128,484.00 BOB' ).
	self assert: (settings accountCellsOf: settings accountRows second) equals: #( 'Euros' '1,500.00 EUR' '1,500.00 EUR' )
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testShowsTheRates [

	self assert: settings rateRows size equals: 1.
	self assert: (settings rateCellsOf: settings rateRows first) equals: #( '30 Nov 2026' '1 USD = 11.70 BOB' )
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testShowsWhereTheDataIsSaved [

	self assert: settings folderText equals: 'Your data is saved in /data'
]

{ #category : 'tests' }
FSSettingsPresenterTest >> testTheDemoSavesNothing [

	| demo |
	demo := FSSettingsPresenter newApplication: FSDemoApplication new model: finances.
	self assert: demo folderText equals: 'Demo: made-up data, nothing is saved'.
	self deny: demo canExport.
	self assert: settings canExport
]
