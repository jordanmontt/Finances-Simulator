"
I am money in several currencies at once, one amount per currency, never converted: what was spent in a month in bolivianos and in euros, or what all accounts hold. Since the boliviano floats, a converted total would change every day although nothing changed; an FSRateBook converts me only to answer a question that needs one currency, as an estimate.

I am a value: arithmetic answers a new bag. A currency whose amount is zero is as if absent.
"
Class {
	#name : 'FSMoneyBag',
	#superclass : 'Object',
	#instVars : [
		'moneys'
	],
	#category : 'FinancesSimulator-Model-Money',
	#package : 'FinancesSimulator-Model',
	#tag : 'Money'
}

{ #category : 'instance creation' }
FSMoneyBag class >> with: aMoney [

	^ self new + aMoney
]

{ #category : 'instance creation' }
FSMoneyBag class >> withAll: someMoneys [

	^ someMoneys inject: self new into: [ :bag :each | bag + each ]
]

{ #category : 'arithmetic' }
FSMoneyBag >> * aNumber [

	^ self withMoneys: (moneys values collect: [ :each | each * aNumber ])
]

{ #category : 'arithmetic' }
FSMoneyBag >> + aMoneyOrBag [

	| result |
	result := moneys copy.
	aMoneyOrBag moneys do: [ :each | result at: each currency put: (self at: each currency) + each ].
	^ self withMoneys: result values
]

{ #category : 'arithmetic' }
FSMoneyBag >> - aMoneyOrBag [

	^ self + aMoneyOrBag negated
]

{ #category : 'arithmetic' }
FSMoneyBag >> / aNumber [

	^ self withMoneys: (moneys values collect: [ :each | each / aNumber ])
]

{ #category : 'comparing' }
FSMoneyBag >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ self moneys = anObject moneys
]

{ #category : 'accessing' }
FSMoneyBag >> at: aCurrency [

	^ moneys at: aCurrency ifAbsent: [ FSMoney zero: aCurrency ]
]

{ #category : 'accessing' }
FSMoneyBag >> currencies [
	"The currencies I hold money in, in the order of their codes"

	^ moneys keys asArray sort: [ :a :b | a code <= b code ]
]

{ #category : 'comparing' }
FSMoneyBag >> hash [

	^ self moneys hash
]

{ #category : 'initialization' }
FSMoneyBag >> initialize [

	super initialize.
	moneys := Dictionary new
]

{ #category : 'testing' }
FSMoneyBag >> isZero [

	^ moneys isEmpty
]

{ #category : 'accessing' }
FSMoneyBag >> moneys [

	^ self currencies collect: [ :each | moneys at: each ]
]

{ #category : 'arithmetic' }
FSMoneyBag >> negated [

	^ self withMoneys: (moneys values collect: [ :each | each negated ])
]

{ #category : 'printing' }
FSMoneyBag >> printOn: aStream [

	moneys ifEmpty: [ ^ aStream nextPutAll: 'nothing' ].
	self moneys do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ' + ' ]
]

{ #category : 'initialization' }
FSMoneyBag >> setMoneys: aDictionary [

	moneys := aDictionary
]

{ #category : 'private' }
FSMoneyBag >> withMoneys: someMoneys [
	"Answer a bag of someMoneys, leaving out the zero ones"

	| dictionary |
	dictionary := Dictionary new.
	someMoneys do: [ :each | each isZero ifFalse: [ dictionary at: each currency put: each ] ].
	^ self class new setMoneys: dictionary
]
