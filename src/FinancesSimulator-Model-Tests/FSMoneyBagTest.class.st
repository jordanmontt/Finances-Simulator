Class {
	#name : 'FSMoneyBagTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Model-Tests-Money',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Money'
}

{ #category : 'tests' }
FSMoneyBagTest >> testAddsEachCurrencyApart [

	| bag |
	bag := (FSMoneyBag with: (FSMoney bob: 100)) + (FSMoney eur: 12) + (FSMoney bob: 50).
	self assert: (bag at: FSCurrency bob) equals: (FSMoney bob: 150).
	self assert: (bag at: FSCurrency eur) equals: (FSMoney eur: 12).
	self assert: (bag at: FSCurrency usd) equals: (FSMoney usd: 0)
]

{ #category : 'tests' }
FSMoneyBagTest >> testAnEmptyBagIsZero [

	self assert: FSMoneyBag new isZero.
	self assert: FSMoneyBag new currencies isEmpty.
	self deny: (FSMoneyBag with: (FSMoney eur: 1)) isZero
]

{ #category : 'tests' }
FSMoneyBagTest >> testCurrenciesAreTheOnesWithMoneyInCodeOrder [

	| bag |
	bag := FSMoneyBag withAll: {
		       (FSMoney usd: 5).
		       (FSMoney eur: 0).
		       (FSMoney bob: 7) }.
	self assert: bag currencies equals: {
		FSCurrency bob.
		FSCurrency usd }.
	self assert: bag moneys equals: {
		(FSMoney bob: 7).
		(FSMoney usd: 5) }
]

{ #category : 'tests' }
FSMoneyBagTest >> testMultipliesAndDividesEveryCurrency [

	| bag |
	bag := FSMoneyBag withAll: {
		       (FSMoney bob: 100).
		       (FSMoney eur: 10) }.
	self assert: bag * 3 / 2 equals: (FSMoneyBag withAll: {
		 (FSMoney bob: 150).
		 (FSMoney eur: 15) })
]

{ #category : 'tests' }
FSMoneyBagTest >> testPrintsEachCurrency [

	self
		assert: (FSMoneyBag withAll: {
			 (FSMoney eur: 12).
			 (FSMoney bob: 1500) }) printString
		equals: '1,500.00 BOB + 12.00 EUR'.
	self assert: FSMoneyBag new printString equals: 'nothing'
]

{ #category : 'tests' }
FSMoneyBagTest >> testSubtractsBagsCurrencyByCurrency [

	| bag |
	bag := (FSMoneyBag withAll: {
		        (FSMoney bob: 100).
		        (FSMoney eur: 10) }) - (FSMoneyBag withAll: {
			        (FSMoney bob: 30).
			        (FSMoney usd: 2) }).
	self assert: bag equals: (FSMoneyBag withAll: {
		 (FSMoney bob: 70).
		 (FSMoney eur: 10).
		 (FSMoney usd: -2) })
]

{ #category : 'tests' }
FSMoneyBagTest >> testZeroAmountsDoNotMakeBagsDifferent [

	self assert: (FSMoneyBag with: (FSMoney eur: 0)) equals: FSMoneyBag new.
	self assert: (FSMoneyBag with: (FSMoney eur: 0)) hash equals: FSMoneyBag new hash.
	self deny: (FSMoneyBag with: (FSMoney eur: 1)) equals: (FSMoneyBag with: (FSMoney bob: 1))
]
