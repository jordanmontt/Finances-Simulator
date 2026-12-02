"
Stories of the loan simulator, with the market of 2 December 2026: an $80,000 apartment in Cochabamba, $20,000 down, an income of Bs 30,000 a month. The expected payments come from an independent reference in Python.
"
Class {
	#name : 'FSApartmentLoanAcceptanceTest',
	#superclass : 'TestCase',
	#instVars : [
		'simulation'
	],
	#category : 'FinancesSimulator-Model-AcceptanceTests',
	#package : 'FinancesSimulator-Model-AcceptanceTests'
}

{ #category : 'helpers' }
FSApartmentLoanAcceptanceTest >> scenarioOf: aBank years: years rateTextEndingWith: aString [

	^ (simulation scenariosFor: years) detect: [ :each | each bank = aBank and: [ each rateText endsWith: aString ] ]
]

{ #category : 'running' }
FSApartmentLoanAcceptanceTest >> setUp [

	super setUp.
	simulation := FSLoanSimulation
		              market: FSLoanMarket december2026
		              price: (FSMoney usd: 80000)
		              downPayment: (FSMoney usd: 20000)
		              monthlyIncome: (FSMoney bob: 30000)
		              provenRent: false
]

{ #category : 'tests' }
FSApartmentLoanAcceptanceTest >> testCommercialLoanWhenTheTreRisesHalfAPoint [
	"The TRE reaches its ceiling of 8 % in the tenth year, so the last year costs 16.50 % instead of 16.83 %"

	| scenario |
	scenario := self scenarioOf: 'Banco Unión' years: 10 rateTextEndingWith: 'TRE rises 0.5 points a year, up to 8 %'.
	self assert: scenario loan firstPayment equals: (FSMoney bob: 9658.66s2).
	self assert: scenario loan highestPayment equals: (FSMoney bob: 11713.08s2).
	self assert: scenario loan schedule last annualRate equals: 165 / 1000.
	self assert: scenario loan totalPaid equals: (FSMoney bob: 1360782.35s2)
]

{ #category : 'tests' }
FSApartmentLoanAcceptanceTest >> testCommercialLoanWhenTheTreStays [

	| scenario |
	scenario := self scenarioOf: 'BCP' years: 20 rateTextEndingWith: 'TRE stays at 3.83 %'.
	self assert: scenario loan firstPayment equals: (FSMoney bob: 8527.77s2).
	self assert: scenario loan highestPayment equals: (FSMoney bob: 9668.46s2).
	self assert: scenario loan totalInterest equals: (FSMoney bob: 1381274.56s2)
]

{ #category : 'tests' }
FSApartmentLoanAcceptanceTest >> testSocialHousingIsCheaperThanCommercial [
	"Over ten years at BISA, social housing pays far less interest than the commercial loan, even if the TRE stays"

	| social commercial |
	social := self scenarioOf: 'BISA' years: 10 rateTextEndingWith: 'Fixed 6.00 %'.
	commercial := self scenarioOf: 'BISA' years: 10 rateTextEndingWith: 'TRE stays at 3.83 %'.
	self assert: social loan totalInterest equals: (FSMoney bob: 238419.74s2).
	self assert: social loan totalInterest < commercial loan totalInterest
]

{ #category : 'tests' }
FSApartmentLoanAcceptanceTest >> testSocialHousingOverTwentyYearsAtBcp [
	"The apartment is social housing at 6 %, and BCP lends it for up to 25 years"

	| scenario |
	scenario := self scenarioOf: 'BCP' years: 20 rateTextEndingWith: 'Fixed 6.00 %'.
	self assert: scenario loan firstPayment equals: (FSMoney bob: 6016.18s2).
	self assert: scenario loan totalInterest equals: (FSMoney bob: 516266.13s2).
	self assert: scenario warnings isEmpty
]
