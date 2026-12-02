"
I test the social housing rules of DS 1842.
"
Class {
	#name : 'FSSocialHousingRulesTest',
	#superclass : 'TestCase',
	#instVars : [
		'rules'
	],
	#category : 'FinancesSimulator-Model-Tests-Loans',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Loans'
}

{ #category : 'running' }
FSSocialHousingRulesTest >> setUp [

	super setUp.
	rules := FSSocialHousingRules new
]

{ #category : 'tests' }
FSSocialHousingRulesTest >> testAYearOfProvenRentNeedsLessIncome [

	self assert: (rules incomeMultipleFor: 200000 provenRent: true) equals: 111 / 50.
	self assert: (rules incomeMultipleFor: 282613 provenRent: true) equals: 5 / 2.
	self assert: (rules incomeMultipleFor: 390000 provenRent: true) equals: 57 / 20
]

{ #category : 'tests' }
FSSocialHousingRulesTest >> testAnApartmentIsWorthAtMost400000Ufv [

	self assert: (rules isEligible: 400000).
	self deny: (rules isEligible: 400001)
]

{ #category : 'tests' }
FSSocialHousingRulesTest >> testIncomeNeededFollowsTheBand [

	self assert: (rules incomeMultipleFor: 200000 provenRent: false) equals: 5 / 2.
	self assert: (rules incomeMultipleFor: 282613 provenRent: false) equals: 57 / 20.
	self assert: (rules incomeMultipleFor: 390000 provenRent: false) equals: 333 / 100
]

{ #category : 'tests' }
FSSocialHousingRulesTest >> testRateCapFollowsTheBand [

	self assert: (rules rateCapFor: 255000) equals: 55 / 1000.
	self assert: (rules rateCapFor: 255001) equals: 6 / 100.
	self assert: (rules rateCapFor: 380000) equals: 6 / 100.
	self assert: (rules rateCapFor: 380001) equals: 65 / 1000
]

{ #category : 'tests' }
FSSocialHousingRulesTest >> testRulesSayWhereTheyComeFrom [

	self assert: (rules source url includesSubstring: 'DS%201842').
	self assert: rules source checkedOn equals: (Date year: 2026 month: 12 day: 2)
]
