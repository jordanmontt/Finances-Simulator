"
I test how incomes, expenses and transfers change account balances.
"
Class {
	#name : 'FSMovementTest',
	#superclass : 'TestCase',
	#instVars : [
		'bisa',
		'cash',
		'euros'
	],
	#category : 'FinancesSimulator-Model-Tests-Movements',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Movements'
}

{ #category : 'running' }
FSMovementTest >> setUp [

	super setUp.
	bisa := FSAccount named: 'BISA' openingBalance: (FSMoney bob: 1000).
	cash := FSAccount named: 'Cash' openingBalance: (FSMoney bob: 0).
	euros := FSAccount named: 'Euros' openingBalance: (FSMoney eur: 500)
]

{ #category : 'tests' }
FSMovementTest >> testAccountCurrencyIsTheCurrencyOfItsOpeningBalance [

	self assert: euros currency equals: FSCurrency eur
]

{ #category : 'tests' }
FSMovementTest >> testExpenseTakesFromItsAccount [

	| expense |
	expense := FSExpense
		           on: (Date year: 2026 month: 12 day: 1)
		           account: cash
		           amount: (FSMoney bob: 45)
		           category: 'Food'.
	self assert: (expense effectOn: cash) equals: (FSMoney bob: -45).
	self assert: (expense effectOn: euros) equals: (FSMoney eur: 0).
	self assert: expense isExpense
]

{ #category : 'tests' }
FSMovementTest >> testIncomeAddsToItsAccountOnly [

	| income |
	income := FSIncome
		          on: (Date year: 2026 month: 11 day: 30)
		          account: bisa
		          amount: (FSMoney bob: 138084)
		          category: 'Salary'.
	self assert: (income effectOn: bisa) equals: (FSMoney bob: 138084).
	self assert: (income effectOn: cash) equals: (FSMoney bob: 0).
	self assert: income isIncome.
	self deny: income isExpense.
	self deny: income isTransfer
]

{ #category : 'tests' }
FSMovementTest >> testMovementKnowsItsMonth [

	| expense |
	expense := FSExpense
		           on: (Date year: 2026 month: 12 day: 15)
		           account: cash
		           amount: (FSMoney bob: 45)
		           category: 'Food'.
	self assert: expense month equals: (Month year: 2026 month: 12)
]

{ #category : 'tests' }
FSMovementTest >> testSubcategoryAndNoteAreEmptyUnlessGiven [

	| expense |
	expense := FSExpense
		           on: (Date year: 2026 month: 12 day: 1)
		           account: cash
		           amount: (FSMoney bob: 45)
		           category: 'Food'.
	self assert: expense subcategory equals: ''.
	self assert: expense note equals: ''.
	expense
		subcategory: 'Lunch';
		note: 'Menu del dia'.
	self assert: expense subcategory equals: 'Lunch'.
	self assert: expense note equals: 'Menu del dia'
]

{ #category : 'tests' }
FSMovementTest >> testTransferBetweenCurrenciesKnowsItsRate [

	| transfer |
	transfer := FSTransfer
		            on: (Date year: 2026 month: 12 day: 1)
		            from: euros
		            to: bisa
		            amountOut: (FSMoney eur: 100)
		            amountIn: (FSMoney bob: 1150.70s2).
	self assert: (transfer effectOn: euros) equals: (FSMoney eur: -100).
	self assert: (transfer effectOn: bisa) equals: (FSMoney bob: 1150.70s2).
	self assert: transfer rate equals: 11.507s3
]

{ #category : 'tests' }
FSMovementTest >> testTransferMovesMoneyBetweenAccounts [

	| transfer |
	transfer := FSTransfer
		            on: (Date year: 2026 month: 12 day: 1)
		            from: bisa
		            to: cash
		            amount: (FSMoney bob: 200).
	self assert: (transfer effectOn: bisa) equals: (FSMoney bob: -200).
	self assert: (transfer effectOn: cash) equals: (FSMoney bob: 200).
	self assert: (transfer effectOn: euros) equals: (FSMoney eur: 0).
	self assert: transfer isTransfer.
	self deny: transfer isIncome.
	self deny: transfer isExpense
]
