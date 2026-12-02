"
I test the Movements page.
"
Class {
	#name : 'FSMovementsPresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'movements'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSMovementsPresenterTest >> setUp [

	super setUp.
	movements := self presenterOn: FSMovementsPresenter
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testAllMovementsNewestFirst [

	self assert: movements rows size equals: 8.
	self assert: movements rows first date equals: (Date year: 2027 month: 1 day: 5).
	self assert: movements rows last date equals: (Date year: 2026 month: 10 day: 1)
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testColumnTitles [

	self assert: movements columnTitles equals: #( 'Date' 'Account' 'Category' 'Amount' 'Note' )
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testColumnsAreNotSortedAsText [
	"Dates like 2 Dec 2026 and signed amounts would sort wrongly as text; the rows stay newest first"

	self assert: movements sortableColumnTitles isEmpty
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testExpenseCellsJoinTheSubcategory [

	| expense |
	expense := FSExpense
		           on: (Date year: 2027 month: 1 day: 10)
		           account: bisa
		           amount: (FSMoney bob: 80)
		           category: 'Food'.
	expense
		subcategory: 'Groceries';
		note: 'Market'.
	finances addMovement: expense.
	self assert: (movements cellsOf: movements rows first) equals: #( '10 Jan 2027' 'BISA' 'Food · Groceries' '-80.00 BOB'
	   'Market' ).
	self assert: (movements amountColorOf: expense) equals: Smalltalk ui theme textColor
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFilterByCategory [

	self assert: movements categoryFilterNames equals: #( 'All categories' 'Food' 'Rent' 'Salary' ).
	movements selectCategoryNamed: 'Food'.
	self assert: movements rows size equals: 4
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFilterByMonth [

	self
		assert: movements monthFilterNames
		equals: #( 'All months' 'January 2027' 'December 2026' 'November 2026' 'October 2026 (adaptation)' ).
	movements selectMonthNamed: 'November 2026'.
	self assert: movements rows size equals: 3
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFilterByType [

	movements selectTypeNamed: 'Expenses'.
	self assert: movements rows size equals: 7.
	movements selectTypeNamed: 'Incomes'.
	self assert: movements rows size equals: 1
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFiltersCombine [

	movements selectMonthNamed: 'November 2026'.
	movements selectCategoryNamed: 'Food'.
	self assert: movements rows size equals: 1
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFiltersSurviveAChange [

	movements selectMonthNamed: 'November 2026'.
	self spend: 50 in: 'Food' on: (Date year: 2026 month: 11 day: 20).
	self assert: movements rows size equals: 4
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFooterAddsUpTheShownMovements [

	self assert: movements footerText equals: '8 movements · income 138,084.00 BOB · expenses 11,600.00 BOB'.
	movements selectMonthNamed: 'January 2027'.
	self assert: movements footerText equals: '1 movement · income 0.00 BOB · expenses 200.00 BOB'
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testIncomeCells [

	| income |
	movements selectTypeNamed: 'Incomes'.
	income := movements rows first.
	self assert: (movements cellsOf: income) equals: #( '30 Nov 2026' 'BISA' 'Salary' '+138,084.00 BOB' '' ).
	self assert: (movements amountColorOf: income) equals: Smalltalk ui theme successTextColor
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testTransferCells [

	| transfer |
	transfer := FSTransfer
		            on: (Date year: 2027 month: 1 day: 10)
		            from: bisa
		            to: euros
		            amountOut: (FSMoney bob: 1300)
		            amountIn: (FSMoney eur: 100).
	finances addMovement: transfer.
	self
		assert: (movements cellsOf: movements rows first)
		equals: #( '10 Jan 2027' 'BISA → Euros' 'Transfer' '1,300.00 BOB → 100.00 EUR' '' ).
	self assert: (movements amountColorOf: transfer) equals: Smalltalk ui theme ghostTextColor
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testTransferInOneCurrencyShowsOneAmount [

	| cash |
	cash := finances addAccount: (FSAccount named: 'Cash' openingBalance: (FSMoney bob: 0)).
	finances addMovement: (FSTransfer
		 on: (Date year: 2027 month: 1 day: 10)
		 from: bisa
		 to: cash
		 amount: (FSMoney bob: 1000)).
	self assert: ((movements cellsOf: movements rows first) at: 4) equals: '1,000.00 BOB'
]
