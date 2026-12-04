"
I am an exchange rate on a date: one unit of the from currency is worth value units of the to currency. Used to value accounts in another currency, for example the official BCB rate.
"
Class {
	#name : 'FSRate',
	#superclass : 'Object',
	#instVars : [
		'date',
		'from',
		'to',
		'value'
	],
	#category : 'FinancesSimulator-Model-Exchange',
	#package : 'FinancesSimulator-Model',
	#tag : 'Exchange'
}

{ #category : 'instance creation' }
FSRate class >> on: aDate from: aCurrency to: anotherCurrency value: aNumber [

	^ self new
		  setDate: aDate
		  from: aCurrency
		  to: anotherCurrency
		  value: aNumber
]

{ #category : 'printing' }
FSRate class >> percentStringOf: aRate [

	^ (aRate * 100 printShowingDecimalPlaces: 2) , ' %'
]

{ #category : 'instance creation' }
FSRate class >> referenceOn: aDate from: aCurrency to: anotherCurrency value: aNumber [

	^ FSReferenceRate
		  on: aDate
		  from: aCurrency
		  to: anotherCurrency
		  value: aNumber
]

{ #category : 'printing' }
FSRate class >> stringOf: aNumber [
	"Print a rate value with the decimals it was typed with"

	aNumber isInteger ifTrue: [ ^ aNumber printString ].
	aNumber class = ScaledDecimal ifTrue: [ ^ aNumber printShowingDecimalPlaces: aNumber scale ].
	^ aNumber printShowingDecimalPlaces: 6
]

{ #category : 'converting' }
FSRate >> convert: aMoney [
	"Convert aMoney, in either of my two currencies, to the other one"

	aMoney currency = from ifTrue: [ ^ FSMoney amount: aMoney amount * value currency: to ].
	^ FSMoney amount: aMoney amount / value currency: from
]

{ #category : 'testing' }
FSRate >> converts: aCurrency to: anotherCurrency [

	^ (from = aCurrency and: [ to = anotherCurrency ]) or: [ from = anotherCurrency and: [ to = aCurrency ] ]
]

{ #category : 'accessing' }
FSRate >> date [

	^ date
]

{ #category : 'accessing' }
FSRate >> daysFrom: aDate [

	^ (date julianDayNumber - aDate julianDayNumber) abs
]

{ #category : 'accessing' }
FSRate >> from [

	^ from
]

{ #category : 'testing' }
FSRate >> isReference [

	^ false
]

{ #category : 'printing' }
FSRate >> printOn: aStream [

	aStream
		print: date;
		nextPutAll: ': 1 ';
		print: from;
		nextPutAll: ' = ';
		print: value;
		space;
		print: to
]

{ #category : 'initialization' }
FSRate >> setDate: aDate from: aCurrency to: anotherCurrency value: aNumber [

	date := aDate.
	from := aCurrency.
	to := anotherCurrency.
	value := aNumber
]

{ #category : 'accessing' }
FSRate >> to [

	^ to
]

{ #category : 'accessing' }
FSRate >> value [

	^ value
]
