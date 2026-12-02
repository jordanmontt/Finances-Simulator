"
I test the Charts page through the data it gives its charts, not their pixels, without opening it.
"
Class {
	#name : 'FSChartsPresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'charts'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSChartsPresenterTest >> setUp [

	super setUp.
	charts := self presenterOn: FSChartsPresenter
]

{ #category : 'tests' }
FSChartsPresenterTest >> testChartsFollowTheFinances [

	self spend: 300 in: 'Transport' on: (Date year: 2027 month: 1 day: 10).
	self assert: charts livingExpensesBars last equals: 'Jan 2027' -> 500.
	self assert: charts categoryBars last equals: 'Transport' -> 300
]

{ #category : 'tests' }
FSChartsPresenterTest >> testLivingExpensesByCategory [

	self assert: charts categoryBars equals: {
		('Rent' -> 6500).
		('Food' -> 5100) }
]

{ #category : 'tests' }
FSChartsPresenterTest >> testLivingExpensesPerMonth [

	self assert: charts livingExpensesBars equals: {
		('Oct 2026' -> 3500).
		('Nov 2026' -> 3500).
		('Dec 2026' -> 4400).
		('Jan 2027' -> 200) }
]

{ #category : 'tests' }
FSChartsPresenterTest >> testNetWorthAtTheEndOfEachMonthThenProjected [

	| projection |
	self assert: (charts netWorthBars collect: [ :each | each key ]) equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' ).
	self assert: charts netWorthBars first value equals: -1500 + (1500 * 13.01027s5).
	self assert: charts netWorthBars last value equals: (finances netWorthIn: FSCurrency bob) amount.
	projection := finances projectionOn: (Date year: 2027 month: 10 day: 31).
	self assert: charts projectedNetWorthBars equals: { ('Oct 2027' -> projection netWorth amount) }
]

{ #category : 'tests' }
FSChartsPresenterTest >> testNetWorthSaysWhenARateIsMissing [

	| dollars |
	dollars := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	dollars addAccount: (FSAccount named: 'Dollars' openingBalance: (FSMoney usd: 100)).
	charts := FSChartsPresenter newApplication: application model: dollars.
	self assert: charts netWorthBars isEmpty.
	self assert: charts chartTitles third equals: 'Net worth: No exchange rate converts USD to BOB yet: add it in Settings'
]

{ #category : 'tests' }
FSChartsPresenterTest >> testOneChartPerQuestion [

	self
		assert: charts chartTitles
		equals:
			#( 'Living expenses per month (BOB)' 'Savings per month (BOB)' 'Net worth at the end of each month, then projected (BOB)'
			   'Living expenses by category (BOB)' )
]

{ #category : 'tests' }
FSChartsPresenterTest >> testSavingsPerMonth [

	self assert: charts savingsBars equals: {
		('Oct 2026' -> -3500).
		('Nov 2026' -> 134584).
		('Dec 2026' -> -4400).
		('Jan 2027' -> -200) }
]

{ #category : 'tests' }
FSChartsPresenterTest >> testTheFigureDrawsEveryChart [

	self assert: (charts figure charts collect: [ :each | each title ]) asArray equals: charts chartTitles.
	self assert: (charts figure charts allSatisfy: [ :each | each artists size = 1 ])
]
