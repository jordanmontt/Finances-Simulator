"
I convert money between currencies with the rates I hold. For a date I use the rate closest in time, preferring the earlier one, because rates are entered by hand and some days have none. A pair with no direct rate is converted through bolivianos.
"
Class {
	#name : 'FSRateBook',
	#superclass : 'Object',
	#instVars : [
		'rates'
	],
	#category : 'FinancesSimulator-Model-Exchange',
	#package : 'FinancesSimulator-Model',
	#tag : 'Exchange'
}

{ #category : 'accessing' }
FSRateBook >> addRate: aRate [

	rates add: aRate.
	^ aRate
]

{ #category : 'converting' }
FSRateBook >> convert: aMoney to: aCurrency on: aDate [

	| bob |
	aMoney currency = aCurrency ifTrue: [ ^ aMoney ].
	^ self
		  convertDirectly: aMoney
		  to: aCurrency
		  on: aDate
		  ifNone: [
			  bob := FSCurrency bob.
			  (aMoney currency = bob or: [ aCurrency = bob ]) ifTrue: [ FSMissingRate signalFrom: aMoney currency to: aCurrency ].
			  self convert: (self convert: aMoney to: bob on: aDate) to: aCurrency on: aDate ]
]

{ #category : 'converting' }
FSRateBook >> convertDirectly: aMoney to: aCurrency on: aDate ifNone: aBlock [

	| candidates |
	candidates := self rates select: [ :each | each converts: aMoney currency to: aCurrency ].
	candidates ifEmpty: [ ^ aBlock value ].
	"The candidates are sorted by date and detectMin: keeps the first minimum, so the earlier rate wins a tie"
	^ (candidates detectMin: [ :each | each daysFrom: aDate ]) convert: aMoney
]

{ #category : 'initialization' }
FSRateBook >> initialize [

	super initialize.
	rates := OrderedCollection new
]

{ #category : 'accessing' }
FSRateBook >> rates [

	^ rates asSortedCollection: [ :a :b | a date <= b date ]
]

{ #category : 'accessing' }
FSRateBook >> removeRate: aRate [

	rates remove: aRate
]
