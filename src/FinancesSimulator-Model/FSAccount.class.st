"
I am an account that holds money in one currency, like a bank account in bolivianos or cash in euros. My opening balance is what I held before the first recorded movement; my currency is its currency.
"
Class {
	#name : 'FSAccount',
	#superclass : 'Object',
	#instVars : [
		'name',
		'openingBalance'
	],
	#category : 'FinancesSimulator-Model-Movements',
	#package : 'FinancesSimulator-Model',
	#tag : 'Movements'
}

{ #category : 'instance creation' }
FSAccount class >> named: aString openingBalance: aMoney [

	^ self new setName: aString openingBalance: aMoney
]

{ #category : 'accessing' }
FSAccount >> currency [

	^ openingBalance currency
]

{ #category : 'accessing' }
FSAccount >> name [

	^ name
]

{ #category : 'accessing' }
FSAccount >> openingBalance [

	^ openingBalance
]

{ #category : 'printing' }
FSAccount >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'initialization' }
FSAccount >> setName: aString openingBalance: aMoney [

	name := aString.
	openingBalance := aMoney
]
