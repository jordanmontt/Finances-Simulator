"
I am a bank's social housing loan (vivienda de interés social): the rate cap of the home's band, fixed for the whole term.
"
Class {
	#name : 'FSSocialHousingOffer',
	#superclass : 'FSLoanOffer',
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'testing' }
FSSocialHousingOffer >> isSocialHousing [

	^ true
]

{ #category : 'accessing' }
FSSocialHousingOffer >> kindName [

	^ 'Social housing'
]

{ #category : 'simulating' }
FSSocialHousingOffer >> scenariosIn: aSimulation years: years [

	| rate |
	rate := aSimulation socialHousingRate.
	^ { (aSimulation
		   scenarioOf: self
		   years: years
		   rateOfMonth: [ :month | rate ]
		   rateText: 'Fixed ' , (self percentText: rate)) }
]

{ #category : 'simulating' }
FSSocialHousingOffer >> scenariosIn: aSimulation years: years tre: aTrePath [
	"The rate is fixed: the TRE does not matter"

	^ self scenariosIn: aSimulation years: years
]
