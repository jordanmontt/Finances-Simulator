"
I test importing a Money Manager backup into FSFinances: it replaces every movement, keeps the accounts the app knows, and adds the others.
"
Class {
	#name : 'FSMoneyManagerImportTest',
	#superclass : 'TestCase',
	#instVars : [
		'finances',
		'bisa',
		'fixture'
	],
	#category : 'FinancesSimulator-Model-Tests-Input',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Input'
}

{ #category : 'helpers' }
FSMoneyManagerImportTest >> import [

	finances importBackup: (FSMoneyManagerBackup readConnection: fixture connection)
]

{ #category : 'running' }
FSMoneyManagerImportTest >> setUp [

	super setUp.
	finances := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	bisa := finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 5000)).
	fixture := FSMoneyManagerBackupFixture new.
	fixture addAccount: 'BISA' currency: 'BOB'.
	fixture addCategory: 'Food'
]

{ #category : 'running' }
FSMoneyManagerImportTest >> tearDown [

	fixture close.
	super tearDown
]

{ #category : 'tests' }
FSMoneyManagerImportTest >> testAddsTheOtherAccountsAtAZeroOpeningBalance [
	"Money Manager's accounts start at zero; a 'modify balance' brings them to what they held"

	| cash |
	fixture addAccount: 'Cash' currency: 'EUR'.
	self import.
	cash := finances accounts detect: [ :each | each name = 'Cash' ].
	self assert: cash openingBalance equals: (FSMoney eur: 0)
]

{ #category : 'tests' }
FSMoneyManagerImportTest >> testIsAnnouncedOnce [

	| count |
	fixture addAccount: 'Cash' currency: 'EUR'.
	fixture
		addExpenseOn: '2026-11-30'
		account: 'BISA'
		amount: 12.5
		category: 'Food'
		note: ''.
	fixture
		addExpenseOn: '2026-11-30'
		account: 'Cash'
		amount: 1.5
		category: 'Food'
		note: ''.
	count := 0.
	finances whenChangedDo: [ count := count + 1 ] for: self.
	self import.
	finances unsubscribe: self.
	self assert: count equals: 1
]

{ #category : 'tests' }
FSMoneyManagerImportTest >> testKeepsAnAccountItKnowsWithItsOpeningBalance [

	fixture
		addExpenseOn: '2026-11-30'
		account: 'BISA'
		amount: 12.5
		category: 'Food'
		note: ''.
	self import.
	self assert: finances accounts asArray equals: { bisa }.
	self assert: finances movements first account identicalTo: bisa.
	self assert: (finances balanceOf: bisa) equals: (FSMoney bob: 4987.5s2)
]

{ #category : 'tests' }
FSMoneyManagerImportTest >> testRefusesAnAccountInAnotherCurrencyAndChangesNothing [

	| old |
	old := finances addMovement: (FSExpense
		        on: (Date year: 2026 month: 10 day: 1)
		        account: bisa
		        amount: (FSMoney bob: 99)
		        category: 'Old').
	fixture addAccount: 'Euros' currency: 'BOB'.
	fixture
		addExpenseOn: '2026-11-30'
		account: 'BISA'
		amount: 12.5
		category: 'Food'
		note: ''.
	finances addAccount: (FSAccount named: 'Euros' openingBalance: (FSMoney eur: 0)).
	self should: [ self import ] raise: FSInvalidInput withExceptionDo: [ :error |
		self assert: error messageText equals: 'The account Euros is in BOB in Money Manager, but in EUR here. Nothing was imported.' ].
	self assert: finances movements asArray equals: { old }.
	self assert: finances accounts size equals: 2
]

{ #category : 'tests' }
FSMoneyManagerImportTest >> testReplacesEveryMovement [

	finances addMovement: (FSExpense
		 on: (Date year: 2026 month: 10 day: 1)
		 account: bisa
		 amount: (FSMoney bob: 99)
		 category: 'Old').
	fixture
		addExpenseOn: '2026-11-30'
		account: 'BISA'
		amount: 12.5
		category: 'Food'
		note: 'Bread'.
	self import.
	self assert: (finances movements collect: [ :each | each note ]) asArray equals: #( 'Bread' )
]
