"
I test FSBankConversion with the user's first invoice: 12,000 EUR bought at 11.507 while the official rate was 13.01027.
"
Class {
	#name : 'FSBankConversionTest',
	#superclass : 'TestCase',
	#instVars : [
		'conversion'
	],
	#category : 'FinancesSimulator-Model-Tests-Exchange',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Exchange'
}

{ #category : 'running' }
FSBankConversionTest >> setUp [

	super setUp.
	conversion := FSBankConversion
		              on: (Date year: 2026 month: 11 day: 30)
		              foreignAmount: (FSMoney eur: 12000)
		              officialRate: 13.01027s5
		              bankRate: 11.507s3
		              total: (FSMoney bob: 138084)
		              discounts: (FSMoney bob: 0)
]

{ #category : 'tests' }
FSBankConversionTest >> testBankCutIsTheOfficialValueMinusWhatWasPaid [

	self assert: conversion bankCut equals: (FSMoney bob: 18039.24s2)
]

{ #category : 'tests' }
FSBankConversionTest >> testBankCutRatio [

	self assert: (conversion bankCutRatio * 10000) rounded equals: 1155
]

{ #category : 'tests' }
FSBankConversionTest >> testDiscountsAreTakenFromTheTotal [

	conversion := FSBankConversion
		              on: (Date year: 2026 month: 11 day: 30)
		              foreignAmount: (FSMoney eur: 12000)
		              officialRate: 13.01027s5
		              bankRate: 11.507s3
		              total: (FSMoney bob: 138000)
		              discounts: (FSMoney bob: 84).
	self assert: conversion isConsistent.
	self assert: conversion bankCut equals: (FSMoney bob: 18123.24s2)
]

{ #category : 'tests' }
FSBankConversionTest >> testEffectiveRate [

	self assert: conversion effectiveRate equals: 11.507s3
]

{ #category : 'tests' }
FSBankConversionTest >> testExpectedTotalIsTheAmountAtTheBankRateLessDiscounts [

	conversion := FSBankConversion
		              on: (Date year: 2026 month: 11 day: 30)
		              foreignAmount: (FSMoney eur: 12000)
		              officialRate: 13.01027s5
		              bankRate: 11.507s3
		              total: (FSMoney bob: 100000)
		              discounts: (FSMoney bob: 84).
	self assert: conversion expectedTotal equals: (FSMoney bob: 138000)
]

{ #category : 'tests' }
FSBankConversionTest >> testMatchesTheIncomeOfTheSameDateAndAmount [

	| account |
	account := FSAccount named: 'BISA' openingBalance: (FSMoney bob: 0).
	self assert: (conversion matches: (FSIncome
		  on: (Date year: 2026 month: 11 day: 30)
		  account: account
		  amount: (FSMoney bob: 138084)
		  category: 'Salary')).
	self deny: (conversion matches: (FSIncome
		  on: (Date year: 2026 month: 12 day: 1)
		  account: account
		  amount: (FSMoney bob: 138084)
		  category: 'Salary')).
	self deny: (conversion matches: (FSIncome
		  on: (Date year: 2026 month: 11 day: 30)
		  account: account
		  amount: (FSMoney bob: 100)
		  category: 'Salary'))
]

{ #category : 'tests' }
FSBankConversionTest >> testOfficialRateCanBeUsedToConvert [

	| rate |
	rate := conversion officialRateEntry.
	self assert: rate date equals: (Date year: 2026 month: 11 day: 30).
	self assert: rate from equals: FSCurrency eur.
	self assert: rate to equals: FSCurrency bob.
	self assert: rate value equals: 13.01027s5
]

{ #category : 'tests' }
FSBankConversionTest >> testOfficialValueIsWhatTheOfficialRateWouldHavePaid [

	self assert: conversion officialValue equals: (FSMoney bob: 156123.24s2)
]

{ #category : 'tests' }
FSBankConversionTest >> testTotalMatchingTheRateIsConsistent [

	self assert: conversion isConsistent
]

{ #category : 'tests' }
FSBankConversionTest >> testTotalNotMatchingTheRateIsInconsistent [

	conversion := FSBankConversion
		              on: (Date year: 2026 month: 11 day: 30)
		              foreignAmount: (FSMoney eur: 12000)
		              officialRate: 13.01027s5
		              bankRate: 11.507s3
		              total: (FSMoney bob: 138080)
		              discounts: (FSMoney bob: 0).
	self deny: conversion isConsistent
]
