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
	self assert: summary cardDetails first equals: 'No exchange rate converts BOB to USD yet: add it in Settings'
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testAMissingRateLeavesTheBarsEmpty [

	finances removeRate: finances rates first.
	self assert: summary apartmentProgress equals: 0.
	self assert: summary apartmentStatus equals: '—'.
	self assert: summary apartmentForecast equals: ''.
	self assert: summary projectionCaptions size equals: 1
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testApartmentGoal [

	self assert: summary apartmentStatus equals: '13 %'.
	self assert: summary apartmentDetail equals: '10,624 of 80,000 USD · 69,376 USD to go'.
	self assert: summary apartmentForecast equals: 'About 37 months (3.1 years) at 1,922 USD a month'.
	self assert: (summary apartmentProgress * 1000) rounded equals: 133
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testCards [

	self assert: summary cardCaptions equals: #( 'Net worth' 'Saved in January 2027' 'Average monthly spending'
	   'The bank kept' ).
	self assert: summary cardValues equals: #( '147,999 BOB' '-200 BOB' '3,950 BOB' '18,039 BOB' ).
	self
		assert: summary cardDetails
		equals: #( '≈ 12,650 USD' 'Income 0 BOB · spent 200 BOB' 'November 2026 to December 2026' '0 BOB in 2027' )
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testEmergencyFund [

	self assert: summary emergencyFundStatus equals: '100 % · complete'.
	self assert: summary emergencyFundDetail equals: '23,700 of 23,700 BOB'.
	self assert: summary emergencyFundForecast equals: '6 months of average spending'.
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
FSSummaryPresenterTest >> testNoProjectionDateLeftIsSaid [

	finances changeSettings: [ :settings | settings projectionDates: { (Date year: 2026 month: 12 day: 31) } ].
	self assert: summary projectionCaptions isEmpty.
	self assert: summary projectionsNote equals: 'No projection date still to come: add one in Plan'
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testProjections [
	"Only the dates still to come, one card each"

	| projection |
	projection := finances projections last.
	self assert: summary projectionCaptions equals: #( 'On 31 Oct 2027' ).
	self assert: summary projectionValues equals: { projection netWorth wholeString }.
	self
		assert: summary projectionDetails
		equals: { ('+' , projection income wholeAmountString , ' payments · -' , projection taxes wholeAmountString , ' taxes · -'
			 , projection expenses wholeAmountString , ' spending') }.
	self assert: summary projectionsNote equals: ''
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testRefreshesWhenTheFinancesChange [

	self spend: 300 in: 'Food' on: (Date year: 2027 month: 1 day: 10).
	self assert: summary cardValues second equals: '-500 BOB'
]

{ #category : 'tests' }
FSSummaryPresenterTest >> testStopsListeningWhenAsked [

	summary stopListening.
	self spend: 300 in: 'Food' on: (Date year: 2027 month: 1 day: 10).
	self assert: summary cardValues second equals: '-200 BOB'
]
