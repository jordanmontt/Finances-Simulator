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
FSSummaryPageTest >> testAMissingRateIsExplainedInsteadOfAnEstimate [

	summary := FSSummaryPage on: self dollarsOnly.
	self assert: summary cardValues first equals: '100 USD'.
	self assert: summary cardDetails first equals: 'No exchange rate converts USD to BOB yet: add it in Settings'.
	self assert: summary apartmentStatus equals: '—'.
	self assert: summary apartmentProgress equals: 0.
	self assert: (summary netWorthChartIn: FSCurrency usd) barLabels equals: #( 'Jan 2027' '31 Oct 2027' )
]

{ #category : 'tests' }
FSSummaryPageTest >> testApartmentGoal [

	self assert: summary apartmentStatus equals: '13 %'.
	self assert: summary apartmentDetail equals: '10,624 of 80,000 USD · 69,376 USD to go'.
	self
		assert: summary apartmentForecast
		equals: 'About 37 months (3.1 years) at 1,922 USD a month · other currencies ≈ at the rates of 30 Nov 2026'.
	self assert: (summary apartmentProgress * 1000) rounded equals: 133
]

{ #category : 'tests' }
FSSummaryPageTest >> testCards [

	self assert: summary cardCaptions equals: #( 'Net worth' 'Saved in January 2027' 'Average monthly spending'
	   'The bank kept' ).
	self assert: summary cardValues equals: #( '128,484 BOB · 1,500 EUR' '-200 BOB' '3,950 BOB' '18,039 BOB' ).
	self
		assert: summary cardDetails
		equals: #( '≈ 147,999 BOB at the rates of 30 Nov 2026' 'Income 0 · spent 200 BOB' 'November 2026 to December 2026'
			   '11.6 % of what the euros were worth' )
]

{ #category : 'tests' }
FSSummaryPageTest >> testEmergencyFund [

	self assert: summary emergencyFundStatus equals: '100 % · complete'.
	self assert: summary emergencyFundDetail equals: '23,700 of 23,700 BOB'.
	self
		assert: summary emergencyFundForecast
		equals: '6 months of average spending in BOB · other currencies ≈ at the rates of 30 Nov 2026'.
	self assert: summary emergencyFundProgress equals: 1
]

{ #category : 'tests' }
FSSummaryPageTest >> testExpensiveMonthsAreInBolivianos [
	"Living costs are in bolivianos; money spent in other currencies only does not make a month expensive"

	summary := FSSummaryPage on: self spendingInEurosOnly.
	self assert: summary expensiveMonthRows isEmpty.
	self assert: summary expensiveMonthsChart barLabels isEmpty.
	self assert: summary expensiveMonthsExplanation equals: 'Living expenses in bolivianos, taxes left out'
]

{ #category : 'tests' }
FSSummaryPageTest >> testHoveringAMonthTellsItsNetWorth [

	(summary netWorthChartIn: FSCurrency bob) hoverBarAt: 4.
	self
		assert: (summary netWorthChartIn: FSCurrency bob) tooltipText
		equals: 'Jan 2027 · ' , (finances netWorth at: FSCurrency bob) wholeString
]

{ #category : 'tests' }
FSSummaryPageTest >> testHoveringAProjectionTellsItsParts [

	| projection bob |
	projection := finances projectionOn: (Date year: 2027 month: 10 day: 31).
	bob := FSCurrency bob.
	(summary netWorthChartIn: bob) hoverBarAt: 5.
	self
		assert: (summary netWorthChartIn: bob) tooltipText
		equals:
			'31 Oct 2027, projected · ' , (projection netWorth at: bob) wholeString , ' · +'
			, (projection income at: bob) wholeAmountString , ' payments · -' , (projection taxes at: bob) wholeAmountString , ' taxes · -'
			, (projection expenses at: bob) wholeAmountString , ' spending'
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

	self assert: summary netWorthChartTitles equals: #( 'BOB' 'EUR' ).
	self
		assert: (summary netWorthChartIn: FSCurrency bob) barLabels
		equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' '31 Oct 2027' ).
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
FSSummaryPageTest >> testSavingsShowEachCurrencyWithItsSign [

	self earn: 1000 on: (Date year: 2027 month: 1 day: 10).
	finances addMovement: (FSExpense
		 on: (Date year: 2027 month: 1 day: 11)
		 account: euros
		 amount: (FSMoney eur: 12)
		 category: 'Web domain').
	self assert: summary cardValues second equals: '+800 BOB · -12 EUR'.
	self assert: summary cardDetails second equals: 'Income 1,000 BOB · spent 200 BOB · 12 EUR'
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
