"
I am one guess of how the TRE (the BCB's reference rate that commercial home loans follow) moves: it starts at today's value and rises the same every year, until it reaches a ceiling. The variable rate of a loan is assumed to change once a year, with the TRE of that year.
"
Class {
	#name : 'FSTrePath',
	#superclass : 'Object',
	#instVars : [
		'name',
		'start',
		'yearlyRise',
		'ceiling'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'instance creation' }
FSTrePath class >> named: aString startingAt: aRate risingEveryYear: aRise upTo: aCeiling [

	^ self new
		  setName: aString
		  start: aRate
		  yearlyRise: aRise
		  ceiling: aCeiling
]

{ #category : 'accessing' }
FSTrePath >> name [

	^ name
]

{ #category : 'initialization' }
FSTrePath >> setName: aString start: aRate yearlyRise: aRise ceiling: aCeiling [

	name := aString.
	start := aRate.
	yearlyRise := aRise.
	ceiling := aCeiling
]

{ #category : 'accessing' }
FSTrePath >> treInYear: aYear [
	"The TRE aYear years from now, this year being 0"

	^ start + (yearlyRise * aYear) min: ceiling
]
