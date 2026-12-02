"
I simulate buying a home with a loan: a price and a down payment in dollars, the monthly income in bolivianos, and whether a year of rent can be proven. For a term, I answer one scenario per social housing offer (when the home is cheap enough) and one per commercial offer and TRE path, each with its warnings.
"
Class {
	#name : 'FSLoanSimulation',
	#superclass : 'Object',
	#instVars : [
		'market',
		'price',
		'downPayment',
		'monthlyIncome',
		'provenRent'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'instance creation' }
FSLoanSimulation class >> market: aMarket price: aPrice downPayment: aDownPayment monthlyIncome: anIncome provenRent: aBoolean [

	^ self new
		  setMarket: aMarket
		  price: aPrice
		  downPayment: aDownPayment
		  monthlyIncome: anIncome
		  provenRent: aBoolean
]

{ #category : 'home' }
FSLoanSimulation >> homeValueInUfv [

	^ self priceInBolivianos amount / market ufv
]

{ #category : 'social housing' }
FSLoanSimulation >> incomeMultiple [

	^ market rules incomeMultipleFor: self homeValueInUfv provenRent: provenRent
]

{ #category : 'social housing' }
FSLoanSimulation >> isSocialHousing [
	"Answer whether the home is cheap enough to be social housing"

	^ market rules isEligible: self homeValueInUfv
]

{ #category : 'accessing' }
FSLoanSimulation >> market [

	^ market
]

{ #category : 'scenarios' }
FSLoanSimulation >> offers [
	"The offers the home can take"

	self isSocialHousing ifTrue: [ ^ market offers ].
	^ market offers reject: [ :each | each isSocialHousing ]
]

{ #category : 'home' }
FSLoanSimulation >> priceInBolivianos [

	^ FSMoney bob: price amount * market exchangeRate
]

{ #category : 'home' }
FSLoanSimulation >> principal [
	"What is borrowed: the price less the down payment, in bolivianos"

	^ FSMoney bob: (price - downPayment) amount * market exchangeRate
]

{ #category : 'scenarios' }
FSLoanSimulation >> scenarioOf: anOffer years: years rateOfMonth: aBlock rateText: aString [

	| loan |
	loan := (FSLoan principal: self principal months: years * 12 rateOfMonth: aBlock)
		        desgravamen: anOffer desgravamenRate;
		        propertyInsurance: market propertyInsuranceRate on: self priceInBolivianos;
		        yourself.
	^ FSLoanScenario
		  offer: anOffer
		  years: years
		  loan: loan
		  rateText: aString
		  warnings: (self warningsOf: anOffer years: years loan: loan)
]

{ #category : 'scenarios' }
FSLoanSimulation >> scenariosFor: years [

	^ self offers flatCollect: [ :each | each scenariosIn: self years: years ]
]

{ #category : 'scenarios' }
FSLoanSimulation >> scenariosFor: years tre: aTrePath [
	"One scenario per offer, the commercial ones with the TRE moving along aTrePath"

	^ self offers flatCollect: [ :each | each scenariosIn: self years: years tre: aTrePath ]
]

{ #category : 'initialization' }
FSLoanSimulation >> setMarket: aMarket price: aPrice downPayment: aDownPayment monthlyIncome: anIncome provenRent: aBoolean [

	market := aMarket.
	price := aPrice.
	downPayment := aDownPayment.
	monthlyIncome := anIncome.
	provenRent := aBoolean
]

{ #category : 'social housing' }
FSLoanSimulation >> socialHousingRate [

	^ market rules rateCapFor: self homeValueInUfv
]

{ #category : 'accessing' }
FSLoanSimulation >> trePaths [

	^ market trePaths
]

{ #category : 'scenarios' }
FSLoanSimulation >> warningsOf: anOffer years: years loan: aLoan [
	"A term longer than the bank gives today, and, for social housing, too little income for the payment"

	| warnings needed |
	warnings := OrderedCollection new.
	years > anOffer longestTerm ifTrue: [
		warnings add: (String streamContents: [ :stream |
			 stream << anOffer bank << ' lends for ' << anOffer longestTerm printString << ' years at most' ]) ].
	anOffer isSocialHousing ifTrue: [
		needed := (aLoan highestPayment * self incomeMultiple) roundedToCents.
		needed > monthlyIncome ifTrue: [
			warnings add: (String streamContents: [ :stream |
				 stream << 'Needs an income of ' << needed printString << ' a month (' << (self incomeMultiple printShowingDecimalPlaces: 2)
				 << ' times the payment)' ]) ] ].
	^ warnings asArray
]
