"
I am a bank's commercial home loan: a first rate for some months, then the TRE plus a spread fixed for the life of the loan.
"
Class {
	#name : 'FSCommercialOffer',
	#superclass : 'FSLoanOffer',
	#instVars : [
		'firstRate',
		'fixedMonths',
		'spread'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'initialization' }
FSCommercialOffer >> firstRate: aRate forMonths: aNumberOfMonths thenTrePlus: aSpread [

	firstRate := aRate.
	fixedMonths := aNumberOfMonths.
	spread := aSpread
]

{ #category : 'testing' }
FSCommercialOffer >> isSocialHousing [

	^ false
]

{ #category : 'accessing' }
FSCommercialOffer >> kindName [

	^ 'Commercial'
]

{ #category : 'rates' }
FSCommercialOffer >> rateOfMonth: aMonth tre: aTrePath [
	"The first rate for the fixed months, then the TRE of that year plus the spread"

	aMonth <= fixedMonths ifTrue: [ ^ firstRate ].
	^ (aTrePath treInYear: aMonth - 1 // 12) + spread
]

{ #category : 'printing' }
FSCommercialOffer >> rateText [
	"Like 11.50 % for 12 months, then TRE + 10.00 %"

	^ String streamContents: [ :stream |
		  stream << (self percentText: firstRate) << ' for ' << fixedMonths printString << ' months, then TRE + '
		  << (self percentText: spread) ]
]

{ #category : 'printing' }
FSCommercialOffer >> rateTextFor: aTrePath [

	^ self rateText , ' · ' , aTrePath name
]

{ #category : 'simulating' }
FSCommercialOffer >> scenariosIn: aSimulation years: years [

	^ aSimulation trePaths collect: [ :path |
		  aSimulation
			  scenarioOf: self
			  years: years
			  rateOfMonth: [ :month | self rateOfMonth: month tre: path ]
			  rateText: (self rateTextFor: path) ]
]

{ #category : 'simulating' }
FSCommercialOffer >> scenariosIn: aSimulation years: years tre: aTrePath [

	^ { (aSimulation
		   scenarioOf: self
		   years: years
		   rateOfMonth: [ :month | self rateOfMonth: month tre: aTrePath ]
		   rateText: self rateText) }
]
