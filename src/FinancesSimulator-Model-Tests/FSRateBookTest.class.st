"
I test currency conversion with FSRateBook.
"
Class {
	#name : 'FSRateBookTest',
	#superclass : 'TestCase',
	#instVars : [
		'book'
	],
	#category : 'FinancesSimulator-Model-Tests-Exchange',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Exchange'
}

{ #category : 'running' }
FSRateBookTest >> setUp [

	super setUp.
	book := FSRateBook new.
	book
		addRate: (FSRate
			 on: (Date year: 2026 month: 11 day: 1)
			 from: FSCurrency eur
			 to: FSCurrency bob
			 value: 13);
		addRate: (FSRate
			 on: (Date year: 2026 month: 11 day: 30)
			 from: FSCurrency eur
			 to: FSCurrency bob
			 value: 13.01027s5);
		addRate: (FSRate
			 on: (Date year: 2026 month: 11 day: 30)
			 from: FSCurrency usd
			 to: FSCurrency bob
			 value: 11.7s1)
]

{ #category : 'tests' }
FSRateBookTest >> testANewerReferenceWinsOverAnOlderTypedRate [

	book := FSRateBook new.
	book
		addRate: (FSRate
			 on: (Date year: 2026 month: 12 day: 1)
			 from: FSCurrency usd
			 to: FSCurrency bob
			 value: 12.50s2);
		addRate: (FSRate
			 referenceOn: (Date year: 2026 month: 12 day: 3)
			 from: FSCurrency usd
			 to: FSCurrency bob
			 value: 12.03s2).
	self
		assert: (book convert: (FSMoney usd: 100) to: FSCurrency bob on: (Date year: 2026 month: 12 day: 3))
		equals: (FSMoney bob: 1203)
]

{ #category : 'tests' }
FSRateBookTest >> testATypedRateWinsOverTheReferenceOfTheSameDay [

	| day |
	day := Date year: 2026 month: 12 day: 3.
	book := FSRateBook new.
	book
		addRate: (FSRate
			 referenceOn: day
			 from: FSCurrency usd
			 to: FSCurrency bob
			 value: 12.03s2);
		addRate: (FSRate
			 on: day
			 from: FSCurrency usd
			 to: FSCurrency bob
			 value: 12.50s2).
	self assert: (book convert: (FSMoney usd: 100) to: FSCurrency bob on: day) equals: (FSMoney bob: 1250)
]

{ #category : 'tests' }
FSRateBookTest >> testAnEstimateInTheSameCurrencyUsesNoRate [

	| estimate |
	estimate := book estimate: (FSMoneyBag with: (FSMoney bob: 10)) in: FSCurrency bob on: (Date year: 2026 month: 12 day: 3).
	self assert: estimate money equals: (FSMoney bob: 10).
	self assert: estimate rates isEmpty.
	self deny: estimate isConverted
]

{ #category : 'tests' }
FSRateBookTest >> testAnEstimateSaysWhichRatesItUsed [

	| estimate |
	estimate := book
		            estimate: (FSMoneyBag withAll: {
			             (FSMoney bob: 1170).
			             (FSMoney eur: 117).
			             (FSMoney usd: 3) })
		            in: FSCurrency usd
		            on: (Date year: 2026 month: 12 day: 3).
	self assert: estimate money equals: (FSMoney usd: 100 + (117 * 13.01027s5 / 11.7s1) + 3).
	self assert: (estimate rates collect: [ :each | each value ]) asArray equals: #( 13.01027s5 11.7s1 ).
	self assert: estimate date equals: (Date year: 2026 month: 11 day: 30)
]

{ #category : 'tests' }
FSRateBookTest >> testClosestRateInTimeIsUsed [

	self
		assert: (book convert: (FSMoney eur: 100) to: FSCurrency bob on: (Date year: 2026 month: 11 day: 20))
		equals: (FSMoney bob: 1301.027s3).
	self
		assert: (book convert: (FSMoney eur: 100) to: FSCurrency bob on: (Date year: 2026 month: 10 day: 1))
		equals: (FSMoney bob: 1300)
]

{ #category : 'tests' }
FSRateBookTest >> testConversionWithoutDirectRateGoesThroughBolivianos [

	self
		assert: (book convert: (FSMoney eur: 117) to: FSCurrency usd on: (Date year: 2026 month: 11 day: 30))
		equals: (FSMoney usd: 117 * 13.01027s5 / 11.7s1)
]

{ #category : 'tests' }
FSRateBookTest >> testConvertsABagCurrencyByCurrency [

	| euroBook bag |
	euroBook := FSRateBook new.
	euroBook addRate: (FSRate
		 on: (Date year: 2026 month: 12 day: 1)
		 from: FSCurrency eur
		 to: FSCurrency bob
		 value: 13).
	bag := FSMoneyBag withAll: {
		       (FSMoney bob: 100).
		       (FSMoney eur: 10) }.
	self assert: (euroBook convertAll: bag to: FSCurrency bob on: (Date year: 2026 month: 12 day: 3)) equals: (FSMoney bob: 230).
	self
		assert: (euroBook convertAll: FSMoneyBag new to: FSCurrency usd on: (Date year: 2026 month: 12 day: 3))
		equals: (FSMoney usd: 0)
]

{ #category : 'tests' }
FSRateBookTest >> testDirectRate [

	self
		assert: (book convert: (FSMoney eur: 100) to: FSCurrency bob on: (Date year: 2026 month: 11 day: 30))
		equals: (FSMoney bob: 1301.027s3)
]

{ #category : 'tests' }
FSRateBookTest >> testEarlierRateWinsATie [

	book := FSRateBook new.
	book
		addRate: (FSRate
			 on: (Date year: 2026 month: 11 day: 20)
			 from: FSCurrency eur
			 to: FSCurrency bob
			 value: 14);
		addRate: (FSRate
			 on: (Date year: 2026 month: 11 day: 10)
			 from: FSCurrency eur
			 to: FSCurrency bob
			 value: 13).
	self
		assert: (book convert: (FSMoney eur: 100) to: FSCurrency bob on: (Date year: 2026 month: 11 day: 15))
		equals: (FSMoney bob: 1300)
]

{ #category : 'tests' }
FSRateBookTest >> testInverseRate [

	self
		assert: (book convert: (FSMoney bob: 1170) to: FSCurrency usd on: (Date year: 2026 month: 11 day: 30))
		equals: (FSMoney usd: 100)
]

{ #category : 'tests' }
FSRateBookTest >> testMissingRateIsAnError [

	self
		should: [ FSRateBook new convert: (FSMoney eur: 1) to: FSCurrency usd on: (Date year: 2026 month: 11 day: 30) ]
		raise: FSMissingRate
]

{ #category : 'tests' }
FSRateBookTest >> testRatesAreSortedByDate [

	self assert: (book rates collect: [ :each | each date ] as: Array) equals: {
		(Date year: 2026 month: 11 day: 1).
		(Date year: 2026 month: 11 day: 30).
		(Date year: 2026 month: 11 day: 30) }
]

{ #category : 'tests' }
FSRateBookTest >> testSameCurrencyIsNotConverted [

	self assert: (book convert: (FSMoney bob: 10) to: FSCurrency bob on: (Date year: 2026 month: 1 day: 1)) equals: (FSMoney bob: 10)
]
