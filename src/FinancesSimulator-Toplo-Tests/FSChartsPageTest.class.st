"
I test the Charts page.
"
Class {
	#name : 'FSChartsPageTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'page'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'tests' }
FSChartsPageTest >> setUp [

	super setUp.
	page := FSChartsPage on: finances
]

{ #category : 'tests' }
FSChartsPageTest >> testALossIsRed [

	self assert: (page chartAt: 2 in: FSCurrency bob) barColors equals: {
		page lossColor.
		page savingColor.
		page lossColor.
		page lossColor }
]

{ #category : 'tests' }
FSChartsPageTest >> testANewCurrencyAddsItsCharts [

	finances addAccount: (FSAccount named: 'Dollars' openingBalance: (FSMoney usd: 100)).
	self assert: (page chartTitles count: [ :each | each endsWith: '(USD)' ]) equals: 4.
	self assert: ((page chartAt: 3 in: FSCurrency usd) barLabels includes: 'Jan 2027')
]

{ #category : 'tests' }
FSChartsPageTest >> testChartsFollowTheFinances [

	self spend: 300 in: 'Transport' on: (Date year: 2027 month: 1 day: 10).
	self assert: (page chartAt: 4 in: FSCurrency bob) barLabels equals: #( 'Rent' 'Food' 'Transport' )
]

{ #category : 'tests' }
FSChartsPageTest >> testEachChartDrawsItsBars [

	self assert: (page chartAt: 1 in: FSCurrency bob) barLabels equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' ).
	self
		assert: (page chartAt: 3 in: FSCurrency bob) barLabels
		equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' '31 Oct 2027' ).
	self assert: (page chartAt: 3 in: FSCurrency eur) barLabels last equals: '31 Oct 2027'.
	self assert: (page chartAt: 4 in: FSCurrency bob) barLabels equals: #( 'Rent' 'Food' )
]

{ #category : 'tests' }
FSChartsPageTest >> testHoveringACategoryShowsItsShare [

	(page chartAt: 4 in: FSCurrency bob) hoverBarAt: 2.
	self assert: (page chartAt: 4 in: FSCurrency bob) tooltipText equals: 'Food · 5,100 BOB · 44 % of living expenses'
]

{ #category : 'tests' }
FSChartsPageTest >> testNetWorthSaysWhenTheProjectionNeedsAnInvoice [

	| dollars |
	dollars := self dollarsOnly.
	dollars addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 2 day: 28) amount: (FSMoney eur: 9500) invoiced: true).
	page := FSChartsPage on: dollars.
	self assert: (page chartAt: 3 in: FSCurrency usd) barLabels equals: #( 'Jan 2027' ).
	self
		assert: page chartTitles third
		equals:
		'Net worth at the end of each month (USD): No exchange rate converts EUR to BOB yet: add a bank invoice on the Exchange page'
]

{ #category : 'tests' }
FSChartsPageTest >> testOneChartPerQuestionAndCurrency [

	self
		assert: page chartTitles
		equals:
			#( 'Living expenses per month (BOB)' 'Living expenses per month (EUR)' 'Savings per month (BOB)' 'Savings per month (EUR)'
			   'Net worth at the end of each month, then projected (BOB)' 'Net worth at the end of each month, then projected (EUR)'
			   'Living expenses by category (BOB)' 'Living expenses by category (EUR)' )
]
