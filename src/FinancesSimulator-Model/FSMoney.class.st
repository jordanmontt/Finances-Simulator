"
I am an amount of money in one currency. My amount is an exact number (an Integer, a Fraction or a ScaledDecimal), never a Float, so sums of many movements stay exact to the cent.

Adding or comparing amounts of different currencies signals FSCurrencyMismatch: converting is the job of an FSRateBook.
"
Class {
	#name : 'FSMoney',
	#superclass : 'Object',
	#instVars : [
		'amount',
		'currency'
	],
	#category : 'FinancesSimulator-Model-Money',
	#package : 'FinancesSimulator-Model',
	#tag : 'Money'
}

{ #category : 'instance creation' }
FSMoney class >> amount: aNumber currency: aCurrency [

	aNumber isFloat ifTrue: [ self error: 'Money amounts must be exact numbers, not Floats' ].
	^ self new setAmount: aNumber currency: aCurrency
]

{ #category : 'instance creation' }
FSMoney class >> bob: aNumber [

	^ self amount: aNumber currency: FSCurrency bob
]

{ #category : 'instance creation' }
FSMoney class >> eur: aNumber [

	^ self amount: aNumber currency: FSCurrency eur
]

{ #category : 'instance creation' }
FSMoney class >> usd: aNumber [

	^ self amount: aNumber currency: FSCurrency usd
]

{ #category : 'instance creation' }
FSMoney class >> zero: aCurrency [

	^ self amount: 0 currency: aCurrency
]

{ #category : 'arithmetic' }
FSMoney >> * aNumber [

	^ self withAmount: amount * aNumber
]

{ #category : 'arithmetic' }
FSMoney >> + aMoney [

	self checkSameCurrencyAs: aMoney.
	^ self withAmount: amount + aMoney amount
]

{ #category : 'arithmetic' }
FSMoney >> - aMoney [

	self checkSameCurrencyAs: aMoney.
	^ self withAmount: amount - aMoney amount
]

{ #category : 'arithmetic' }
FSMoney >> / aNumber [

	^ self withAmount: amount / aNumber
]

{ #category : 'comparing' }
FSMoney >> < aMoney [

	self checkSameCurrencyAs: aMoney.
	^ amount < aMoney amount
]

{ #category : 'comparing' }
FSMoney >> <= aMoney [

	^ (aMoney < self) not
]

{ #category : 'comparing' }
FSMoney >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ currency = anObject currency and: [ amount = anObject amount ]
]

{ #category : 'comparing' }
FSMoney >> > aMoney [

	^ aMoney < self
]

{ #category : 'comparing' }
FSMoney >> >= aMoney [

	^ (self < aMoney) not
]

{ #category : 'accessing' }
FSMoney >> amount [

	^ amount
]

{ #category : 'printing' }
FSMoney >> amountString [

	^ String streamContents: [ :stream | self printAmountOn: stream ]
]

{ #category : 'private' }
FSMoney >> checkSameCurrencyAs: aMoney [

	currency = aMoney currency ifFalse: [ FSCurrencyMismatch signalBetween: currency and: aMoney currency ]
]

{ #category : 'accessing' }
FSMoney >> currency [

	^ currency
]

{ #category : 'comparing' }
FSMoney >> hash [

	^ currency hash bitXor: amount asFraction hash
]

{ #category : 'testing' }
FSMoney >> isNegative [

	^ amount < 0
]

{ #category : 'testing' }
FSMoney >> isPositive [

	^ amount > 0
]

{ #category : 'testing' }
FSMoney >> isZero [

	^ amount isZero
]

{ #category : 'comparing' }
FSMoney >> max: aMoney [

	^ self < aMoney
		  ifTrue: [ aMoney ]
		  ifFalse: [ self ]
]

{ #category : 'comparing' }
FSMoney >> min: aMoney [

	^ self < aMoney
		  ifTrue: [ self ]
		  ifFalse: [ aMoney ]
]

{ #category : 'converting' }
FSMoney >> moneys [
	"As an FSMoneyBag answers them, so a bag adds a money as it adds another bag"

	^ { self }
]

{ #category : 'arithmetic' }
FSMoney >> negated [

	^ self withAmount: amount negated
]

{ #category : 'printing' }
FSMoney >> printAmountOn: aStream [
	"Two decimals and a comma every three digits, like 138,084.00"

	| cents |
	cents := (amount * 100) rounded.
	cents < 0 ifTrue: [ aStream nextPut: $- ].
	self printGrouped: cents abs // 100 on: aStream.
	aStream
		nextPut: $.;
		nextPutAll: (cents abs \\ 100 printPaddedWith: $0 to: 2)
]

{ #category : 'printing' }
FSMoney >> printGrouped: anInteger on: aStream [
	"A comma every three digits, like 138,084"

	| digits |
	digits := anInteger printString.
	digits withIndexDo: [ :digit :index |
		(index > 1 and: [ digits size - index + 1 \\ 3 = 0 ]) ifTrue: [ aStream nextPut: $, ].
		aStream nextPut: digit ]
]

{ #category : 'printing' }
FSMoney >> printOn: aStream [

	self printAmountOn: aStream.
	aStream
		space;
		print: currency
]

{ #category : 'arithmetic' }
FSMoney >> ratioTo: aMoney [

	self checkSameCurrencyAs: aMoney.
	^ amount / aMoney amount
]

{ #category : 'arithmetic' }
FSMoney >> roundedToCents [

	^ self withAmount: ((amount * 100) rounded / 100 asScaledDecimal: 2)
]

{ #category : 'initialization' }
FSMoney >> setAmount: aNumber currency: aCurrency [

	amount := aNumber.
	currency := aCurrency
]

{ #category : 'printing' }
FSMoney >> wholeAmountString [
	"Rounded to a unit, without the currency: 147,999"

	| units |
	units := amount rounded.
	^ String streamContents: [ :stream |
		  units < 0 ifTrue: [ stream nextPut: $- ].
		  self printGrouped: units abs on: stream ]
]

{ #category : 'printing' }
FSMoney >> wholeString [
	"Rounded to a unit, for a value read at a glance: 147,999 BOB"

	^ self wholeAmountString , ' ' , currency printString
]

{ #category : 'private' }
FSMoney >> withAmount: aNumber [

	^ self class amount: aNumber currency: currency
]
