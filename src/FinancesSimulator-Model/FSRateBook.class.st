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

	^ (self ratesFrom: aMoney currency to: aCurrency on: aDate) inject: aMoney into: [ :money :rate | rate convert: money ]
]

{ #category : 'converting' }
FSRateBook >> convertAll: aMoneyBag to: aCurrency on: aDate [

	^ aMoneyBag moneys inject: (FSMoney zero: aCurrency) into: [ :sum :each | sum + (self convert: each to: aCurrency on: aDate) ]
]

{ #category : 'converting' }
FSRateBook >> estimate: aMoneyBag in: aCurrency on: aDate [

	| used |
	used := IdentitySet new.
	aMoneyBag currencies do: [ :each | used addAll: (self ratesFrom: each to: aCurrency on: aDate) ].
	^ FSEstimate
		  money: (self convertAll: aMoneyBag to: aCurrency on: aDate)
		  rates: (used asArray sort: [ :a :b | a date < b date or: [ a date = b date and: [ a from code <= b from code ] ] ])
]

{ #category : 'initialization' }
FSRateBook >> initialize [

	super initialize.
	rates := OrderedCollection new
]

{ #category : 'converting' }
FSRateBook >> rateConverting: aCurrency to: anotherCurrency on: aDate ifNone: aBlock [
	"The rate closest in time; on the same day, a rate the user typed wins over a reference"

	| candidates |
	candidates := self rates select: [ :each | each converts: aCurrency to: anotherCurrency ].
	candidates ifEmpty: [ ^ aBlock value ].
	"The candidates are sorted by date and detectMin: keeps the first minimum, so the earlier rate wins a tie"
	^ candidates detectMin: [ :each |
		  (each daysFrom: aDate) * 2 + (each isReference
			   ifTrue: [ 1 ]
			   ifFalse: [ 0 ]) ]
]

{ #category : 'accessing' }
FSRateBook >> rates [

	^ rates asSortedCollection: [ :a :b | a date <= b date ]
]

{ #category : 'converting' }
FSRateBook >> ratesFrom: aCurrency to: anotherCurrency on: aDate [
	"The rates a conversion takes: none in the same currency, a direct one, else two through bolivianos"

	| bob |
	aCurrency = anotherCurrency ifTrue: [ ^ #(  ) ].
	^ { (self
		   rateConverting: aCurrency
		   to: anotherCurrency
		   on: aDate
		   ifNone: [
			   bob := FSCurrency bob.
			   (aCurrency = bob or: [ anotherCurrency = bob ]) ifTrue: [ FSMissingRate signalFrom: aCurrency to: anotherCurrency ].
			   ^ (self ratesFrom: aCurrency to: bob on: aDate) , (self ratesFrom: bob to: anotherCurrency on: aDate) ]) }
]

{ #category : 'accessing' }
FSRateBook >> removeRate: aRate [

	rates remove: aRate
]
