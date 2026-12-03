Class {
	#name : 'FSMoneyManagerBackupTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture',
		'accounts'
	],
	#category : 'FinancesSimulator-Model-Tests-Input',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Input'
}

{ #category : 'helpers' }
FSMoneyManagerBackupTest >> movements [

	^ (FSMoneyManagerBackup readConnection: fixture connection) movementsOn: accounts
]

{ #category : 'running' }
FSMoneyManagerBackupTest >> setUp [

	super setUp.
	fixture := FSMoneyManagerBackupFixture new.
	fixture addAccount: 'Bank' currency: 'BOB'.
	fixture addAccount: 'Café ' currency: 'EUR'.
	fixture addCategory: '🍔 Food'.
	fixture addSubcategory: 'Groceries' of: '🍔 Food'.
	fixture addCategory: '💼 Work'.
	accounts := Dictionary new.
	accounts at: 'Bank' put: (FSAccount named: 'Bank' openingBalance: (FSMoney bob: 0)).
	accounts at: 'Café' put: (FSAccount named: 'Café' openingBalance: (FSMoney eur: 0))
]

{ #category : 'running' }
FSMoneyManagerBackupTest >> tearDown [

	fixture close.
	super tearDown
]

{ #category : 'tests' }
FSMoneyManagerBackupTest >> testOrdersTheMovementsByDateThenByWhenTheyWereTyped [

	fixture
		addExpenseOn: '2026-11-30'
		account: 'Bank'
		amount: 2.0
		category: 'Groceries'
		note: 'second'.
	fixture
		addExpenseOn: '2026-11-29'
		account: 'Bank'
		amount: 1.0
		category: 'Groceries'
		note: 'first'.
	fixture
		addExpenseOn: '2026-11-30'
		account: 'Bank'
		amount: 3.0
		category: 'Groceries'
		note: 'third'.
	self assert: (self movements collect: [ :each | each note ]) asArray equals: #( 'first' 'second' 'third' )
]

{ #category : 'tests' }
FSMoneyManagerBackupTest >> testReadsABackupFile [

	| file fileFixture backup |
	file := FileLocator temp / ('FSMoneyManagerBackupTest-' , UUID new asString , '.mmbak').
	fileFixture := FSMoneyManagerBackupFixture inFile: file.
	[
		fileFixture addAccount: 'Bank' currency: 'BOB'.
		fileFixture close.
		backup := FSMoneyManagerBackup readFile: file.
		self assert: backup accountNames asArray equals: #( 'Bank' ) ] ensure: [ file ensureDelete ]
]

{ #category : 'tests' }
FSMoneyManagerBackupTest >> testReadsABalanceAdjustmentAsAnIncome [
	"Money Manager's 'modify balance' raises the balance of an account to what it really holds"

	| adjustment |
	fixture addBalanceAdjustmentOn: '2024-08-29' account: 'Café ' amount: 584.57.
	adjustment := self movements first.
	self assert: adjustment isIncome.
	self assert: adjustment amount equals: (FSMoney eur: 584.57s2).
	self assert: adjustment category equals: 'Balance adjustment'.
	self assert: adjustment note equals: 'Recount'
]

{ #category : 'tests' }
FSMoneyManagerBackupTest >> testReadsATransferWithTheAmountOfEachAccount [
	"Money Manager keeps it as two rows; it is one movement"

	| transfers transfer |
	fixture
		addTransferOn: '2026-11-18'
		from: 'Café '
		to: 'Bank'
		out: 100.0
		in: 1300.0
		note: 'Change'.
	transfers := self movements.
	self assert: transfers size equals: 1.
	transfer := transfers first.
	self assert: transfer isTransfer.
	self assert: transfer date equals: (Date year: 2026 month: 11 day: 18).
	self assert: transfer fromAccount identicalTo: (accounts at: 'Café').
	self assert: transfer toAccount identicalTo: (accounts at: 'Bank').
	self assert: transfer amountOut equals: (FSMoney eur: 100).
	self assert: transfer amountIn equals: (FSMoney bob: 1300).
	self assert: transfer note equals: 'Change'
]

{ #category : 'tests' }
FSMoneyManagerBackupTest >> testReadsAnExpenseUnderItsCategoryAndSubcategory [

	| expense |
	fixture
		addExpenseOn: '2026-11-30'
		account: 'Café '
		amount: 21.08
		category: 'Groceries'
		note: 'Marché'.
	expense := self movements first.
	self assert: expense isExpense.
	self assert: expense date equals: (Date year: 2026 month: 11 day: 30).
	self assert: expense account identicalTo: (accounts at: 'Café').
	self assert: expense amount equals: (FSMoney eur: 21.08s2).
	self assert: expense category equals: '🍔 Food'.
	self assert: expense subcategory equals: 'Groceries'.
	self assert: expense note equals: 'Marché'
]

{ #category : 'tests' }
FSMoneyManagerBackupTest >> testReadsAnIncomeUnderACategoryWithoutSubcategory [

	| income |
	fixture
		addIncomeOn: '2026-11-28'
		account: 'Bank'
		amount: 138084.0
		category: '💼 Work'
		note: ''.
	income := self movements first.
	self assert: income isIncome.
	self assert: income account identicalTo: (accounts at: 'Bank').
	self assert: income amount equals: (FSMoney bob: 138084).
	self assert: income category equals: '💼 Work'.
	self assert: income subcategory equals: ''
]

{ #category : 'tests' }
FSMoneyManagerBackupTest >> testReadsTheAccountsInTheirOrderWithTheirCurrencies [
	"Names are trimmed: Money Manager may keep a space after one"

	| backup |
	backup := FSMoneyManagerBackup readConnection: fixture connection.
	self assert: backup accountNames asArray equals: #( 'Bank' 'Café' ).
	self assert: (backup currencyOfAccountNamed: 'Café') equals: FSCurrency eur.
	self assert: (backup currencyOfAccountNamed: 'Bank') equals: FSCurrency bob
]

{ #category : 'tests' }
FSMoneyManagerBackupTest >> testSkipsDeletedMovements [

	fixture
		addDeletedExpenseOn: '2026-11-30'
		account: 'Bank'
		amount: 10.0
		category: 'Groceries'.
	self assert: self movements isEmpty
]
