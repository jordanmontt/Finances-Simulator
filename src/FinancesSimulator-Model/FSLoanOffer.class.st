"
I am a bank's home loan: the longest term it gives today (in years), its desgravamen rate (life cover, per year, on the balance owed) and where my numbers come from. My subclasses say what rate each month pays, and build the scenarios of a simulation.
"
Class {
	#name : 'FSLoanOffer',
	#superclass : 'Object',
	#instVars : [
		'bank',
		'longestTerm',
		'desgravamenRate',
		'source'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'instance creation' }
FSLoanOffer class >> bank: aString longestTerm: years desgravamen: aYearlyRate source: aSource [

	^ self new
		  setBank: aString
		  longestTerm: years
		  desgravamen: aYearlyRate
		  source: aSource
]

{ #category : 'accessing' }
FSLoanOffer >> bank [

	^ bank
]

{ #category : 'accessing' }
FSLoanOffer >> desgravamenRate [

	^ desgravamenRate
]

{ #category : 'testing' }
FSLoanOffer >> isSocialHousing [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
FSLoanOffer >> kindName [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
FSLoanOffer >> longestTerm [
	"The longest term, in years, the bank gives today"

	^ longestTerm
]

{ #category : 'printing' }
FSLoanOffer >> percentText: aRate [

	^ FSRate percentStringOf: aRate
]

{ #category : 'simulating' }
FSLoanOffer >> scenariosIn: aSimulation years: years [
	"Answer the scenarios of this offer over years: one per way its rate may move"

	^ self subclassResponsibility
]

{ #category : 'simulating' }
FSLoanOffer >> scenariosIn: aSimulation years: years tre: aTrePath [

	^ self subclassResponsibility
]

{ #category : 'initialization' }
FSLoanOffer >> setBank: aString longestTerm: years desgravamen: aYearlyRate source: aSource [

	bank := aString.
	longestTerm := years.
	desgravamenRate := aYearlyRate.
	source := aSource
]

{ #category : 'accessing' }
FSLoanOffer >> source [

	^ source
]
