"
I test the Summary page.
"
Class {
	#name : 'FSSummaryPageTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'summary'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'tests' }
FSSummaryPageTest >> setUp [

	super setUp.
	summary := FSSummaryPage on: finances
]

{ #category : 'tests' }
FSSummaryPageTest >> testAMissingRateEmptiesTheExpensiveMonthsAndSaysWhy [

	summary := FSSummaryPage on: self spendingInEurosOnly.
	self assert: summary expensiveMonthRows isEmpty.
	self assert: summary expensiveMonthsChart barLabels isEmpty.
	self assert: summary expensiveMonthsExplanation equals: 'No exchange rate converts EUR to BOB yet: add it in Settings'
]

{ #category : 'tests' }
FSSummaryPageTest >> testAMissingRateIsExplainedInsteadOfANumber [

	summary := FSSummaryPage on: self dollarsOnly.
	self assert: summary cardValues first equals: '—'.
	self assert: summary cardDetails first equals: 'No exchange rate converts USD to BOB yet: add it in Settings'.
	self assert: summary apartmentStatus equals: '—'.
	self assert: summary apartmentProgress equals: 0.
	self assert: summary netWorthChart barLabels isEmpty.
	self assert: summary netWorthExplanation equals: 'No exchange rate converts USD to BOB yet: add it in Settings'
]

{ #category : 'tests' }
FSSummaryPageTest >> testApartmentGoal [

	self assert: summary apartmentStatus equals: '13 %'.
	self assert: summary apartmentDetail equals: '10,624 of 80,000 USD · 69,376 USD to go'.
	self assert: summary apartmentForecast equals: 'About 37 months (3.1 years) at 1,922 USD a month'.
	self assert: (summary apartmentProgress * 1000) rounded equals: 133
]

{ #category : 'tests' }
FSSummaryPageTest >> testCards [

	self assert: summary cardCaptions equals: #( 'Net worth' 'Saved in January 2027' 'Average monthly spending'
	   'The bank kept' ).
	self assert: summary cardValues equals: #( '147,999 BOB' '-200 BOB' '3,950 BOB' '18,039 BOB' ).
	self
		assert: summary cardDetails
		equals:
		#( '≈ 12,650 USD' 'Income 0 BOB · spent 200 BOB' 'November 2026 to December 2026' '11.6 % of what the euros were worth' )
]

{ #category : 'tests' }
FSSummaryPageTest >> testEmergencyFund [

	self assert: summary emergencyFundStatus equals: '100 % · complete'.
	self assert: summary emergencyFundDetail equals: '23,700 of 23,700 BOB'.
	self assert: summary emergencyFundForecast equals: '6 months of average spending'.
	self assert: summary emergencyFundProgress equals: 1
]

{ #category : 'tests' }
FSSummaryPageTest >> testHoveringAMonthTellsItsNetWorth [

	summary netWorthChart hoverBarAt: 4.
	self assert: summary netWorthChart tooltipText equals: 'Jan 2027 · ' , (finances netWorthIn: FSCurrency bob) wholeString
]

{ #category : 'tests' }
FSSummaryPageTest >> testHoveringAProjectionTellsItsParts [

	| projection |
	projection := finances projectionOn: (Date year: 2027 month: 10 day: 31).
	summary netWorthChart hoverBarAt: 5.
	self
		assert: summary netWorthChart tooltipText
		equals:
			'31 Oct 2027, projected · ' , projection netWorth wholeString , ' · +' , projection income wholeAmountString , ' payments · -'
			, projection taxes wholeAmountString , ' taxes · -' , projection expenses wholeAmountString , ' spending'
]

{ #category : 'tests' }
FSSummaryPageTest >> testMostExpensiveMonths [

	self
		assert: summary expensiveMonthRows
		equals: #( #( 'December 2026' '4,400' ) #( 'October 2026 (adaptation)' '3,500' ) #( 'November 2026' '3,500' )
			   #( 'January 2027' '200' ) ).
	self assert: summary expensiveMonthsChart barLabels equals: #( 'Dec 2026' 'Oct 2026' 'Nov 2026' 'Jan 2027' )
]

{ #category : 'tests' }
FSSummaryPageTest >> testNetWorthPastThenProjected [

	self assert: summary netWorthChart barLabels equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' '31 Oct 2027' ).
	self
		assert: summary netWorthExplanation
		equals: 'At the end of each month; the lighter bars are what the plan projects. Hover a bar for its parts.'
]

{ #category : 'tests' }
FSSummaryPageTest >> testOnlyTheSixMostExpensiveMonths [

	(1 to: 4) do: [ :month | self spend: 100 in: 'Food' on: (Date year: 2026 month: month day: 1) ].
	self assert: summary expensiveMonthRows size equals: 6.
	self assert: summary expensiveMonthsChart barLabels size equals: 6
]

{ #category : 'tests' }
FSSummaryPageTest >> testRefreshesWhenTheFinancesChange [

	self spend: 300 in: 'Food' on: (Date year: 2027 month: 1 day: 10).
	self assert: summary cardValues second equals: '-500 BOB'.
	self assert: summary expensiveMonthRows last equals: #( 'January 2027' '500' )
]

{ #category : 'tests' }
FSSummaryPageTest >> testSavingsShowTheirSign [

	self earn: 1000 on: (Date year: 2027 month: 1 day: 10).
	self assert: summary cardValues second equals: '+800 BOB'
]

{ #category : 'tests' }
FSSummaryPageTest >> testStopsListeningWhenAsked [

	summary stopListening.
	self spend: 300 in: 'Food' on: (Date year: 2027 month: 1 day: 10).
	self assert: summary cardValues second equals: '-200 BOB'
]
