Class {
	#name : 'FSLoanPageTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'loan'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'running' }
FSLoanPageTest >> setUp [

	super setUp.
	loan := FSLoanPage on: finances.
	self showInWindow: loan
]

{ #category : 'helpers' }
FSLoanPageTest >> simulatePrice: aPrice income: anIncome [

	self inWindow: [
		loan typePrice: aPrice downPayment: '20000' income: anIncome.
		loan selectTermNamed: '10 years'.
		loan pressSimulate ]
]

{ #category : 'running' }
FSLoanPageTest >> tearDown [

	space close.
	loan stopListening.
	super tearDown
]

{ #category : 'tests' }
FSLoanPageTest >> testAProvenRentLowersTheIncomeNeeded [

	self inWindow: [ loan checkProvenRent ].
	self simulatePrice: '80000' income: '20000'.
	self assert: (loan rows first warnings last includesSubstring: '(2.50 times the payment)')
]

{ #category : 'tests' }
FSLoanPageTest >> testAskForTheIncomeFirst [

	self assert: loan rows isEmpty.
	self assert: loan messageText equals: 'Type your monthly income, in bolivianos, to see the offers.'.
	self deny: loan messageIsAnError.
	self assert: loan cardValues equals: #( '—' '—' '—' )
]

{ #category : 'tests' }
FSLoanPageTest >> testChangingTheTermSimulatesAgain [

	self simulatePrice: '80000' income: '30000'.
	self inWindow: [ loan selectTermNamed: '20 years' ].
	self assert: (loan rows allSatisfy: [ :each | each years = 20 ]).
	self assert: loan offersTitleText equals: 'Offers over 20 years'
]

{ #category : 'tests' }
FSLoanPageTest >> testEachWarningOnItsOwnLine [

	self simulatePrice: '80000' income: '20000'.
	self
		assert: loan rows third warnings
		equals: #( 'Banco Unión lends for 5 years at most' 'Needs an income of 24,875.60 BOB a month (2.85 times the payment)' ).
	self assert: (loan warningLinesOf: loan rows third) equals: loan rows third warnings asArray
]

{ #category : 'tests' }
FSLoanPageTest >> testEverySourceIsShown [

	| sources |
	sources := loan sourceTexts.
	self assert: (sources includes:
		 'TRE: https://www.bcb.gob.bo/webdocs/tasas_interes/otras_tasas/NUEVA%20TRE%20GESTION-2026.pdf (checked 2026-12-02)').
	self assert:
		(sources includes: 'BISA: https://sjoven.bisa.com/assets/upload/files/TARIFARIO%20ACTUALIZADO.pdf (checked 2026-12-02)').
	self assert: (sources anySatisfy: [ :each | each beginsWith: 'Banco Ganadero: ' ]).
	self assert: (sources anySatisfy: [ :each | each beginsWith: 'Social housing rules: ' ])
]

{ #category : 'tests' }
FSLoanPageTest >> testInvalidInputShowsWhy [

	self simulatePrice: 'a lot' income: '30000'.
	self assert: loan messageText equals: '"a lot" is not a number'.
	self assert: loan messageIsAnError.
	self assert: loan rows isEmpty.
	self assert: loan cardValues equals: #( '—' '—' '—' )
]

{ #category : 'tests' }
FSLoanPageTest >> testOneRowPerScenario [

	self simulatePrice: '80000' income: '30000'.
	self assert: loan rows size equals: 15.
	self assert: loan listedRowCount equals: 15.
	self
		assert: (loan cellsOf: loan rows first)
		equals: #( 'BISA · Social housing' '8,871.80 BOB' '8,871.80 BOB' '238,419.74 BOB' '1,026,188.09 BOB' ).
	self assert: loan messageText equals: ''
]

{ #category : 'tests' }
FSLoanPageTest >> testPriceAndDownPaymentStartFromThePlan [

	self assert: loan inputTexts equals: #( '80000.00' '10623.88' '' )
]

{ #category : 'tests' }
FSLoanPageTest >> testStoppingEndsTheProcessOfTheTermSelect [

	| before page |
	before := Process allProcesses count: [ :each | each isTerminated not ].
	page := FSLoanPage on: finances.
	page stopListening.
	self assert: (Process allProcesses count: [ :each | each isTerminated not ]) equals: before
]

{ #category : 'tests' }
FSLoanPageTest >> testTheHomeIsDescribed [

	self simulatePrice: '80000' income: '30000'.
	self assert: loan cardCaptions equals: #( 'You borrow' 'The home is worth' 'Social housing' ).
	self assert: loan cardValues equals: #( '717,600.00 BOB' '956,800.00 BOB' 'Yes, at 6.00 %' ).
	self
		assert: loan cardDetails
		equals: #( 'The price less the down payment' '282,613 UFV' 'Worth at most 400,000 UFV: a fixed rate' )
]

{ #category : 'tests' }
FSLoanPageTest >> testTheRateAndThePathOfTheTreAreOnTwoLines [

	self simulatePrice: '80000' income: '30000'.
	self assert: (loan rateLinesOf: loan rows first) equals: #( 'Fixed 6.00 %' ).
	self assert: (loan rateLinesOf: loan rows fourth) equals: #( '12.25 % for 12 months, then TRE + 12.25 %'
	   'TRE stays at 3.83 %' )
]

{ #category : 'tests' }
FSLoanPageTest >> testTheRentCheckboxIsExplained [

	self
		assert: loan provenRentHint
		equals:
		'For social housing, the bank asks for less income when you can show a year of rent paid: 2.50 times the payment instead of 2.85, for example.'
]

{ #category : 'tests' }
FSLoanPageTest >> testTheSourcesShowOnlyWhenAsked [

	self deny: loan sourcesAreShown.
	self assert: loan sourcesButtonText equals: 'Show the sources'.
	self inWindow: [ loan pressSources ].
	self assert: loan sourcesAreShown.
	self assert: loan sourcesButtonText equals: 'Hide the sources'.
	self inWindow: [ loan pressSources ].
	self deny: loan sourcesAreShown
]

{ #category : 'tests' }
FSLoanPageTest >> testTooExpensiveForSocialHousingIsSaid [

	self simulatePrice: '120000' income: '30000'.
	self assert: loan cardValues third equals: 'No'.
	self assert: loan cardDetails third equals: 'Worth more than 400,000 UFV'
]
