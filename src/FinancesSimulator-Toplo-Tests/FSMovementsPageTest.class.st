Class {
	#name : 'FSMovementsPageTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'movements'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'running' }
FSMovementsPageTest >> setUp [

	super setUp.
	movements := FSMovementsPage on: finances
]

{ #category : 'running' }
FSMovementsPageTest >> tearDown [

	movements stopListening.
	super tearDown
]

{ #category : 'tests' }
FSMovementsPageTest >> testAllMovementsNewestFirst [

	movements selectMonthNamed: 'All months'.
	self assert: movements rows size equals: 8.
	self assert: movements rows first date equals: (Date year: 2027 month: 1 day: 5).
	self assert: movements rows last date equals: (Date year: 2026 month: 10 day: 1).
	self assert: movements listedRowCount equals: 8.
	self assert: movements countText equals: '8 movements'
]

{ #category : 'tests' }
FSMovementsPageTest >> testCardsAddUpEachCurrencyApart [

	finances addMovement: (FSExpense
		 on: (Date year: 2027 month: 1 day: 10)
		 account: euros
		 amount: (FSMoney eur: 12)
		 category: 'Web domain').
	movements selectMonthNamed: 'January 2027'.
	self assert: movements cardValues second equals: '200 BOB · 12 EUR'
]

{ #category : 'tests' }
FSMovementsPageTest >> testCardsAddUpTheShownMovements [

	movements selectMonthNamed: 'All months'.
	self assert: movements cardCaptions equals: #( 'Income' 'Spent' 'Transfers' ).
	self assert: movements cardValues equals: #( '+138,084 BOB' '11,600 BOB' '0' ).
	self assert: movements cardDetails equals: #( '1 income' '7 expenses' 'Between your accounts' ).
	movements selectMonthNamed: 'January 2027'.
	self assert: movements cardValues equals: #( '0' '200 BOB' '0' ).
	self assert: movements cardDetails equals: #( '0 incomes' '1 expense' 'Between your accounts' )
]

{ #category : 'tests' }
FSMovementsPageTest >> testCategoryChartFollowsTheMonth [

	self assert: (movements categoryChartIn: FSCurrency bob) barLabels equals: #( 'Food' ).
	movements selectMonthNamed: 'December 2026'.
	self assert: (movements categoryChartIn: FSCurrency bob) barLabels equals: #( 'Food' 'Rent' ).
	movements selectMonthNamed: 'All months'.
	self assert: (movements categoryChartIn: FSCurrency bob) barLabels equals: #( 'Rent' 'Food' )
]

{ #category : 'tests' }
FSMovementsPageTest >> testClickingACategoryShowsItsMovements [

	movements selectMonthNamed: 'All months'.
	(movements categoryChartIn: FSCurrency bob) clickBarAt: 2.
	self assert: movements selectedCategoryName equals: 'Food'.
	self assert: movements rows size equals: 4
]

{ #category : 'tests' }
FSMovementsPageTest >> testExpenseRowJoinsTheSubcategoryAndTheNote [

	| expense amount |
	expense := FSExpense
		           on: (Date year: 2027 month: 1 day: 10)
		           account: bisa
		           amount: (FSMoney bob: 80)
		           category: 'Food'.
	expense
		subcategory: 'Groceries';
		note: 'Market'.
	finances addMovement: expense.
	self assert: (movements cellsOf: movements rows first) equals: #( '10 Jan 2027' 'Food · Groceries' 'BISA · Market'
	   '-80.00 BOB' ).
	amount := movements newAmountLabelOf: expense.
	self assert: amount colorToken equals: #'color-text'.
	self deny: amount isBold
]

{ #category : 'tests' }
FSMovementsPageTest >> testFilterByCategory [

	movements selectMonthNamed: 'All months'.
	self assert: movements categoryFilterNames equals: #( 'All categories' 'Food' 'Rent' 'Salary' ).
	movements selectCategoryNamed: 'Food'.
	self assert: movements rows size equals: 4
]

{ #category : 'tests' }
FSMovementsPageTest >> testFilterByMonth [

	self
		assert: movements monthFilterNames
		equals: #( 'All months' 'January 2027' 'December 2026' 'November 2026' 'October 2026 (adaptation)' ).
	movements selectMonthNamed: 'November 2026'.
	self assert: movements rows size equals: 3.
	self assert: movements listedRowCount equals: 3.
	self assert: movements countText equals: '3 movements'
]

{ #category : 'tests' }
FSMovementsPageTest >> testFilterByType [

	movements selectMonthNamed: 'All months'.
	self assert: movements typeFilterNames equals: #( 'All types' 'Incomes' 'Expenses' 'Transfers' ).
	movements selectTypeNamed: 'Expenses'.
	self assert: movements rows size equals: 7.
	movements selectTypeNamed: 'Incomes'.
	self assert: movements rows size equals: 1.
	self assert: movements countText equals: '1 movement'
]

{ #category : 'tests' }
FSMovementsPageTest >> testFiltersCombine [

	movements selectMonthNamed: 'November 2026'.
	movements selectCategoryNamed: 'Food'.
	self assert: movements rows size equals: 1
]

{ #category : 'tests' }
FSMovementsPageTest >> testFiltersSurviveAChange [

	movements selectMonthNamed: 'November 2026'.
	self spend: 50 in: 'Food' on: (Date year: 2026 month: 11 day: 20).
	self assert: movements rows size equals: 4.
	self assert: movements selectedMonthName equals: 'November 2026'
]

{ #category : 'tests' }
FSMovementsPageTest >> testForeignMoneyStaysInItsCurrency [

	| dollars |
	dollars := self dollarsOnly.
	dollars addMovement: (FSExpense
		 on: (Date year: 2027 month: 1 day: 10)
		 account: dollars accounts first
		 amount: (FSMoney usd: 20)
		 category: 'Food').
	movements stopListening.
	movements := FSMovementsPage on: dollars.
	self assert: movements rows size equals: 1.
	self assert: movements cardValues second equals: '20 USD'.
	self assert: (movements categoryChartIn: FSCurrency usd) barLabels equals: #( 'Food' )
]

{ #category : 'tests' }
FSMovementsPageTest >> testIncomeIsGreenAndBold [

	| income amount |
	movements selectMonthNamed: 'All months'.
	movements selectTypeNamed: 'Incomes'.
	income := movements rows first.
	self assert: (movements cellsOf: income) equals: #( '30 Nov 2026' 'Salary' 'BISA' '+138,084.00 BOB' ).
	amount := movements newAmountLabelOf: income.
	self assert: amount colorToken equals: #'fs-color-gain'.
	self assert: amount isBold
]

{ #category : 'tests' }
FSMovementsPageTest >> testOneCategoryChartPerCurrencySpentInTheMonth [

	finances addMovement: (FSExpense
		 on: (Date year: 2027 month: 1 day: 10)
		 account: euros
		 amount: (FSMoney eur: 12)
		 category: 'Web domain').
	self assert: movements categoryChartTitles equals: #( 'Spent by category, BOB' 'Spent by category, EUR' ).
	self assert: (movements categoryChartIn: FSCurrency eur) barLabels equals: #( 'Web domain' ).
	movements selectMonthNamed: 'December 2026'.
	self assert: movements categoryChartTitles equals: #( 'Spent by category, BOB' )
]

{ #category : 'tests' }
FSMovementsPageTest >> testShowsTheLatestMonthFirst [

	self assert: movements monthFilterNames first equals: 'All months'.
	self assert: movements selectedMonthName equals: 'January 2027'.
	self assert: movements rows size equals: 1
]

{ #category : 'tests' }
FSMovementsPageTest >> testStoppingEndsTheProcessesOfTheFilters [

	| before page |
	before := (Process allProcesses select: [ :each | each isTerminated not ]) size.
	page := FSMovementsPage on: finances.
	page stopListening.
	self assert: (Process allProcesses select: [ :each | each isTerminated not ]) size equals: before
]

{ #category : 'tests' }
FSMovementsPageTest >> testStopsListeningWhenAsked [

	| page |
	page := FSMovementsPage on: finances.
	page stopListening.
	self spend: 300 in: 'Food' on: (Date year: 2027 month: 1 day: 10).
	self assert: page rows size equals: 1
]

{ #category : 'tests' }
FSMovementsPageTest >> testTheListHasAScrollBar [
	"A Toplo list shows none unless asked"

	self assert: movements listHasScrollBar
]

{ #category : 'tests' }
FSMovementsPageTest >> testTransferInOneCurrencyShowsOneAmount [

	| cash |
	cash := finances addAccount: (FSAccount named: 'Cash' openingBalance: (FSMoney bob: 0)).
	finances addMovement: (FSTransfer
		 on: (Date year: 2027 month: 1 day: 10)
		 from: bisa
		 to: cash
		 amount: (FSMoney bob: 1000)).
	self assert: ((movements cellsOf: movements rows first) at: 4) equals: '1,000.00 BOB'
]

{ #category : 'tests' }
FSMovementsPageTest >> testTransferRow [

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
		equals: #( '10 Jan 2027' 'Transfer' 'BISA → Euros' '1,300.00 BOB → 100.00 EUR' ).
	self assert: (movements newAmountLabelOf: transfer) colorToken equals: #'fs-color-text-secondary'
]
