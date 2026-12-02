"
I am a currency, known by its ISO 4217 code (BOB, EUR, USD). Two currencies with the same code are equal.
"
Class {
	#name : 'FSCurrency',
	#superclass : 'Object',
	#instVars : [
		'code'
	],
	#category : 'FinancesSimulator-Model-Money',
	#package : 'FinancesSimulator-Model',
	#tag : 'Money'
}

{ #category : 'instance creation' }
FSCurrency class >> bob [

	^ self code: #BOB
]

{ #category : 'instance creation' }
FSCurrency class >> code: aSymbol [

	^ self new setCode: aSymbol
]

{ #category : 'instance creation' }
FSCurrency class >> eur [

	^ self code: #EUR
]

{ #category : 'instance creation' }
FSCurrency class >> fromCode: aString [

	^ self code: aString asUppercase asSymbol
]

{ #category : 'instance creation' }
FSCurrency class >> usd [

	^ self code: #USD
]

{ #category : 'comparing' }
FSCurrency >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ code = anObject code
]

{ #category : 'accessing' }
FSCurrency >> code [

	^ code
]

{ #category : 'comparing' }
FSCurrency >> hash [

	^ code hash
]

{ #category : 'printing' }
FSCurrency >> printOn: aStream [

	aStream nextPutAll: code
]

{ #category : 'initialization' }
FSCurrency >> setCode: aSymbol [

	code := aSymbol
]
