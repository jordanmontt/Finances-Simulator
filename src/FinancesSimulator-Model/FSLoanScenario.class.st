"
I am one way to pay a home: an offer, a term in years, the loan it gives, how its rate moves (as text), and what to watch out for.
"
Class {
	#name : 'FSLoanScenario',
	#superclass : 'Object',
	#instVars : [
		'offer',
		'years',
		'loan',
		'rateText',
		'warnings'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'instance creation' }
FSLoanScenario class >> offer: anOffer years: years loan: aLoan rateText: aString warnings: someTexts [

	^ self new
		  setOffer: anOffer
		  years: years
		  loan: aLoan
		  rateText: aString
		  warnings: someTexts
]

{ #category : 'accessing' }
FSLoanScenario >> bank [

	^ offer bank
]

{ #category : 'testing' }
FSLoanScenario >> isSocialHousing [

	^ offer isSocialHousing
]

{ #category : 'accessing' }
FSLoanScenario >> kindName [

	^ offer kindName
]

{ #category : 'accessing' }
FSLoanScenario >> loan [

	^ loan
]

{ #category : 'accessing' }
FSLoanScenario >> offer [

	^ offer
]

{ #category : 'accessing' }
FSLoanScenario >> rateText [
	"How the rate moves, such as 'Fixed 6.00 %'"

	^ rateText
]

{ #category : 'initialization' }
FSLoanScenario >> setOffer: anOffer years: aNumber loan: aLoan rateText: aString warnings: someTexts [

	offer := anOffer.
	years := aNumber.
	loan := aLoan.
	rateText := aString.
	warnings := someTexts
]

{ #category : 'accessing' }
FSLoanScenario >> warnings [

	^ warnings
]

{ #category : 'accessing' }
FSLoanScenario >> years [

	^ years
]
