"
I test the Summary page.
"
Class {
	#name : 'FSSummaryPresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'summary'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSSummaryPresenterTest >> setUp [

	super setUp.
	summary := self presenterOn: FSSummaryPresenter
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testAMissingRateIsExplainedInsteadOfANumber [

	finances removeRate: finances rates first.
	self assert: (summary netWorthText includesSubstring: 'No exchange rate converts')
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testAMissingRateLeavesTheBarsEmpty [

	finances removeRate: finances rates first.
	self assert: summary apartmentProgress equals: 0.
	self assert: summary projectionRows size equals: 2
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testApartmentGoal [

	self
		assert: summary apartmentText
		equals: '10,623.88 USD of 80,000.00 USD · 69,376.12 USD missing · about 37 months (3.1 years) at 1,921.62 USD a month'.
	self assert: (summary apartmentProgress * 1000) rounded equals: 133
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testAverageSpend [

	self assert: summary averageSpendText equals: '3,950.00 BOB a month (November 2026 to December 2026)'
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testEmergencyFund [

	self assert: summary emergencyFundText equals: '23,700.00 BOB of 23,700.00 BOB (6 months of spend) · complete'.
	self assert: summary emergencyFundProgress equals: 1
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testMostExpensiveMonthsComeFirst [

	self assert: (summary expensiveMonthRows collect: [ :each | each key ]) equals: {
		(Month year: 2026 month: 12).
		(Month year: 2026 month: 10).
		(Month year: 2026 month: 11).
		(Month year: 2027 month: 1) }.
	self assert: (summary monthNameOf: (Month year: 2026 month: 10)) equals: 'October 2026 (adaptation)'
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testNetWorthInBolivianosAndDollars [

	self assert: summary netWorthText equals: '147,999.41 BOB · 12,649.52 USD'
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testProjections [

	| rows |
	rows := summary projectionRows.
	self assert: (rows collect: [ :each | each date ]) equals: {
		(Date year: 2026 month: 12 day: 31).
		(Date year: 2027 month: 10 day: 31) }
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testRefreshesWhenTheFinancesChange [

	self spend: 300 in: 'Food' on: (Date year: 2027 month: 1 day: 10).
	self assert: (summary thisMonthText includesSubstring: 'expenses 500.00 BOB')
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testStopsListeningWhenAsked [

	summary stopListening.
	self spend: 300 in: 'Food' on: (Date year: 2027 month: 1 day: 10).
	self assert: (summary thisMonthText includesSubstring: 'expenses 200.00 BOB')
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testThisMonth [

	self assert: summary thisMonthText equals: 'January 2027: income 0.00 BOB · expenses 200.00 BOB · savings -200.00 BOB'
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testWhatTheBankKept [

	self assert: summary bankCutText equals: '18,039.24 BOB in total · 0.00 BOB in 2027'
]
