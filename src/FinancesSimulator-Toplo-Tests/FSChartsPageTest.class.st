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

	self assert: (page chartAt: 2) barColors equals: {
		page lossColor.
		page savingColor.
		page lossColor.
		page lossColor }
]

{ #category : 'tests' }
FSChartsPageTest >> testChartsFollowTheFinances [

	self spend: 300 in: 'Transport' on: (Date year: 2027 month: 1 day: 10).
	self assert: (page chartAt: 4) barLabels equals: #( 'Rent' 'Food' 'Transport' )
]

{ #category : 'tests' }
FSChartsPageTest >> testEachChartDrawsItsBars [

	self assert: (page chartAt: 1) barLabels equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' ).
	self assert: (page chartAt: 3) barLabels equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' '31 Oct 2027' ).
	self assert: (page chartAt: 4) barLabels equals: #( 'Rent' 'Food' )
]

{ #category : 'tests' }
FSChartsPageTest >> testHoveringACategoryShowsItsShare [

	(page chartAt: 4) hoverBarAt: 2.
	self assert: (page chartAt: 4) tooltipText equals: 'Food · 5,100 BOB · 44 % of living expenses'
]

{ #category : 'tests' }
FSChartsPageTest >> testNetWorthSaysWhenARateIsMissing [

	page := FSChartsPage on: self dollarsOnly.
	self assert: (page chartAt: 3) barLabels isEmpty.
	self assert: page chartTitles third equals: 'Net worth: No exchange rate converts USD to BOB yet: add it in Settings'
]

{ #category : 'tests' }
FSChartsPageTest >> testOneChartPerQuestion [

	self
		assert: page chartTitles
		equals:
			#( 'Living expenses per month (BOB)' 'Savings per month (BOB)' 'Net worth at the end of each month, then projected (BOB)'
			   'Living expenses by category (BOB)' )
]
