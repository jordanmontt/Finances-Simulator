"
I test FSLoanSimulation with the market of 2 December 2026: an $80,000 apartment with $20,000 down. The expected payments come from an independent reference in Python.
"
Class {
	#name : 'FSLoanSimulationTest',
	#superclass : 'TestCase',
	#instVars : [
		'market'
	],
	#category : 'FinancesSimulator-Model-Tests-Loans',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Loans'
}

{ #category : 'helpers' }
FSLoanSimulationTest >> scenarioOf: aBank socialHousing: aBoolean in: someScenarios [

	^ someScenarios detect: [ :each | each bank = aBank and: [ each isSocialHousing = aBoolean ] ]
]

{ #category : 'running' }
FSLoanSimulationTest >> setUp [

	super setUp.
	market := FSLoanMarket december2026
]

{ #category : 'helpers' }
FSLoanSimulationTest >> simulationOf: aPrice income: anIncome [

	^ FSLoanSimulation
		  market: market
		  price: (FSMoney usd: aPrice)
		  downPayment: (FSMoney usd: 20000)
		  monthlyIncome: (FSMoney bob: anIncome)
		  provenRent: false
]

{ #category : 'tests' }
FSLoanSimulationTest >> testCommercialScenarioFollowsTheTre [
	"With the TRE rising 1 point a year, BCP's rate goes from 11.50 % to 18 %, when the TRE reaches its ceiling of 8 %"

	| scenarios rising |
	scenarios := ((self simulationOf: 80000 income: 30000) scenariosFor: 20) select: [ :each |
		             each bank = 'BCP' and: [ each isSocialHousing not ] ].
	self assert: scenarios size equals: 3.
	rising := scenarios detect: [ :each | each rateText endsWith: '1 point a year, up to 8 %' ].
	self assert: rising rateText equals: '11.50 % for 12 months, then TRE + 10.00 % · TRE rises 1 point a year, up to 8 %'.
	self assert: rising loan firstPayment equals: (FSMoney bob: 8527.77s2).
	self assert: rising loan highestPayment equals: (FSMoney bob: 11737.31s2).
	self assert: (rising loan schedule collect: [ :each | each annualRate ]) max equals: 18 / 100
]

{ #category : 'tests' }
FSLoanSimulationTest >> testEveryNumberSaysWhereItComesFrom [

	| december |
	december := Date year: 2026 month: 12 day: 2.
	self assert: (market offers allSatisfy: [ :each | each source checkedOn = december ]).
	self assert: market referenceSource checkedOn equals: december.
	self assert: market propertyInsuranceSource checkedOn equals: december.
	self assert: market treSource checkedOn equals: december.
	self assert: market treCeilingSource checkedOn equals: december
]

{ #category : 'tests' }
FSLoanSimulationTest >> testOneScenarioPerOfferAndTrePath [

	| scenarios |
	scenarios := (self simulationOf: 80000 income: 30000) scenariosFor: 10.
	self assert: (scenarios count: [ :each | each isSocialHousing ]) equals: 3.
	self assert: (scenarios count: [ :each | each isSocialHousing not ]) equals: 12.
	self assert: (scenarios allSatisfy: [ :each | each loan months = 120 ])
]

{ #category : 'tests' }
FSLoanSimulationTest >> testPriceInBolivianosAndUfv [

	| simulation |
	simulation := self simulationOf: 80000 income: 30000.
	self assert: simulation priceInBolivianos equals: (FSMoney bob: 956800).
	self assert: simulation principal equals: (FSMoney bob: 717600).
	self assert: simulation homeValueInUfv rounded equals: 282613.
	self assert: simulation isSocialHousing.
	self assert: simulation socialHousingRate equals: 6 / 100
]

{ #category : 'tests' }
FSLoanSimulationTest >> testScenariosForOneTrePath [
	"One scenario per offer; the path is chosen, so a commercial rate does not repeat it"

	| simulation path scenarios bcp |
	simulation := self simulationOf: 80000 income: 30000.
	path := simulation trePaths last.
	scenarios := simulation scenariosFor: 20 tre: path.
	self assert: scenarios size equals: 7.
	bcp := self scenarioOf: 'BCP' socialHousing: false in: scenarios.
	self assert: bcp rateText equals: '11.50 % for 12 months, then TRE + 10.00 %'.
	self assert: bcp loan highestPayment equals: (FSMoney bob: 11737.31s2).
	self assert: (self scenarioOf: 'BISA' socialHousing: true in: scenarios) rateText equals: 'Fixed 6.00 %'
]

{ #category : 'tests' }
FSLoanSimulationTest >> testSocialHousingNeedsEnoughIncome [

	| scenario |
	scenario := self scenarioOf: 'BISA' socialHousing: true in: ((self simulationOf: 80000 income: 20000) scenariosFor: 10).
	self assert: scenario warnings equals: #( 'Needs an income of 25,284.63 BOB a month (2.85 times the payment)' )
]

{ #category : 'tests' }
FSLoanSimulationTest >> testSocialHousingScenario [

	| scenario |
	scenario := self scenarioOf: 'BISA' socialHousing: true in: ((self simulationOf: 80000 income: 30000) scenariosFor: 10).
	self assert: scenario loan firstPayment equals: (FSMoney bob: 8871.80s2).
	self assert: scenario loan totalInterest equals: (FSMoney bob: 238419.74s2).
	self assert: scenario rateText equals: 'Fixed 6.00 %'.
	self assert: scenario warnings isEmpty
]

{ #category : 'tests' }
FSLoanSimulationTest >> testTermLongerThanTheBankGives [

	| scenario |
	scenario := self scenarioOf: 'Banco Unión' socialHousing: true in: ((self simulationOf: 80000 income: 30000) scenariosFor: 10).
	self assert: scenario warnings equals: #( 'Banco Unión lends for 5 years at most' )
]

{ #category : 'tests' }
FSLoanSimulationTest >> testTooExpensiveForSocialHousing [

	| simulation |
	simulation := self simulationOf: 120000 income: 30000.
	self deny: simulation isSocialHousing.
	self assert: ((simulation scenariosFor: 10) noneSatisfy: [ :each | each isSocialHousing ])
]
