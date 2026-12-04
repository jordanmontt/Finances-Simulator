Class {
	#name : 'FSBcbRatesTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Model-Tests-Exchange',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Exchange'
}

{ #category : 'tests' }
FSBcbRatesTest >> testAFileWithOnlyItsHeaderHasNoRate [

	self assert: (FSBcbRates ratesIn: 'date,currency,bob_per_unit
') isEmpty
]

{ #category : 'tests' }
FSBcbRatesTest >> testAnotherFileIsAnError [

	self should: [ FSBcbRates ratesIn: '<html>Not found</html>' ] raise: FSInvalidInput
]

{ #category : 'tests' }
FSBcbRatesTest >> testReadsEachLineAsAReferenceRateToBolivianos [

	| rates |
	rates := FSBcbRates ratesIn: 'date,currency,bob_per_unit
2026-12-02,EUR,12.99209
2026-12-03,USD,12.03
'.
	self assert: rates size equals: 2.
	self assert: (rates allSatisfy: [ :each | each isReference ]).
	self assert: rates first date equals: (Date year: 2026 month: 12 day: 2).
	self assert: rates first from equals: FSCurrency eur.
	self assert: rates first to equals: FSCurrency bob.
	self assert: rates first value equals: 12.99209s5.
	self assert: rates last value equals: 12.03s2
]
