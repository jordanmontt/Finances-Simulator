"
I test FSMoney and FSCurrency.
"
Class {
	#name : 'FSMoneyTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Model-Tests-Money',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Money'
}

{ #category : 'tests' }
FSMoneyTest >> testAddingAmountsOfDifferentCurrenciesFails [

	self should: [ (FSMoney bob: 10) + (FSMoney eur: 10) ] raise: FSCurrencyMismatch
]

{ #category : 'tests' }
FSMoneyTest >> testAddingAmountsOfTheSameCurrency [

	self assert: (FSMoney bob: 10) + (FSMoney bob: 5.25s2) equals: (FSMoney bob: 15.25s2)
]

{ #category : 'tests' }
FSMoneyTest >> testAmountsOfDifferentCurrenciesAreNotEqual [

	self deny: (FSMoney bob: 10) equals: (FSMoney eur: 10)
]

{ #category : 'tests' }
FSMoneyTest >> testComparing [

	self assert: (FSMoney bob: 10) < (FSMoney bob: 11).
	self deny: (FSMoney bob: 11) < (FSMoney bob: 10).
	self assert: (FSMoney bob: 11) > (FSMoney bob: 10).
	self should: [ (FSMoney bob: 10) < (FSMoney usd: 11) ] raise: FSCurrencyMismatch
]

{ #category : 'tests' }
FSMoneyTest >> testCurrenciesWithTheSameCodeAreEqual [

	self assert: FSCurrency bob equals: (FSCurrency code: #BOB).
	self assert: FSCurrency bob hash equals: (FSCurrency code: #BOB) hash.
	self deny: FSCurrency bob equals: FSCurrency eur
]

{ #category : 'tests' }
FSMoneyTest >> testCurrencyFromCodeIgnoresCase [

	self assert: (FSCurrency fromCode: 'usd') equals: FSCurrency usd
]

{ #category : 'tests' }
FSMoneyTest >> testCurrencyPrintsItsCode [

	self assert: FSCurrency eur printString equals: 'EUR'
]

{ #category : 'tests' }
FSMoneyTest >> testDividingByANumber [

	self assert: (FSMoney bob: 36000) / 12 equals: (FSMoney bob: 3000)
]

{ #category : 'tests' }
FSMoneyTest >> testEqualityIgnoresTheNumberClass [

	self assert: (FSMoney bob: 10) equals: (FSMoney bob: 10.00s2).
	self assert: (FSMoney bob: 10) hash equals: (FSMoney bob: 10.00s2) hash
]

{ #category : 'tests' }
FSMoneyTest >> testFloatAmountsAreRefused [

	self should: [ FSMoney bob: 0.1 ] raise: Error
]

{ #category : 'tests' }
FSMoneyTest >> testMaxAndMin [

	self assert: ((FSMoney bob: 10) max: (FSMoney bob: 3)) equals: (FSMoney bob: 10).
	self assert: ((FSMoney bob: 10) min: (FSMoney bob: 3)) equals: (FSMoney bob: 3)
]

{ #category : 'tests' }
FSMoneyTest >> testMultiplyingByANumber [

	self assert: (FSMoney eur: 12000) * 11.507s3 equals: (FSMoney eur: 138084)
]

{ #category : 'tests' }
FSMoneyTest >> testNegated [

	self assert: (FSMoney bob: 10) negated equals: (FSMoney bob: -10)
]

{ #category : 'tests' }
FSMoneyTest >> testPrintString [

	self assert: (FSMoney bob: 138084) printString equals: '138,084.00 BOB'.
	self assert: (FSMoney eur: -1234.5s1) printString equals: '-1,234.50 EUR'.
	self assert: (FSMoney usd: 2 / 3) printString equals: '0.67 USD'
]

{ #category : 'tests' }
FSMoneyTest >> testRatioToAnotherAmount [

	self assert: ((FSMoney bob: 25) ratioTo: (FSMoney bob: 100)) equals: 1 / 4
]

{ #category : 'tests' }
FSMoneyTest >> testRoundedToCents [

	self assert: (FSMoney bob: 1 / 3) roundedToCents equals: (FSMoney bob: 0.33s2).
	self assert: (FSMoney bob: 2 / 3) roundedToCents equals: (FSMoney bob: 0.67s2)
]

{ #category : 'tests' }
FSMoneyTest >> testSignTests [

	self assert: (FSMoney bob: 1) isPositive.
	self deny: (FSMoney bob: 0) isPositive.
	self assert: (FSMoney bob: -1) isNegative
]

{ #category : 'tests' }
FSMoneyTest >> testSubtracting [

	self assert: (FSMoney usd: 80000) - (FSMoney usd: 30000) equals: (FSMoney usd: 50000)
]

{ #category : 'tests' }
FSMoneyTest >> testWholeAmountString [

	self assert: (FSMoney bob: 147998.5s1) wholeAmountString equals: '147,999'.
	self assert: (FSMoney usd: -3791.2s1) wholeAmountString equals: '-3,791'
]

{ #category : 'tests' }
FSMoneyTest >> testWholeString [

	self assert: (FSMoney bob: 147999.405s3) wholeString equals: '147,999 BOB'.
	self assert: (FSMoney usd: 1921.62s2) wholeString equals: '1,922 USD'.
	self assert: (FSMoney bob: -3791) wholeString equals: '-3,791 BOB'.
	self assert: (FSMoney bob: 0) wholeString equals: '0 BOB'
]

{ #category : 'tests' }
FSMoneyTest >> testZero [

	self assert: (FSMoney zero: FSCurrency usd) isZero.
	self assert: (FSMoney zero: FSCurrency usd) currency equals: FSCurrency usd
]
