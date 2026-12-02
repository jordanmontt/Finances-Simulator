"
I am a payment of the contract that has not arrived yet, in its foreign currency. Projections value me at the rate the bank actually paid for past payments, and take taxes off me when I am invoiced.
"
Class {
	#name : 'FSPlannedPayment',
	#superclass : 'Object',
	#instVars : [
		'date',
		'amount',
		'isInvoiced'
	],
	#category : 'FinancesSimulator-Model-Planning',
	#package : 'FinancesSimulator-Model',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
FSPlannedPayment class >> on: aDate amount: aMoney invoiced: aBoolean [

	^ self new setDate: aDate amount: aMoney invoiced: aBoolean
]

{ #category : 'accessing' }
FSPlannedPayment >> amount [

	^ amount
]

{ #category : 'accessing' }
FSPlannedPayment >> currency [

	^ amount currency
]

{ #category : 'accessing' }
FSPlannedPayment >> date [

	^ date
]

{ #category : 'testing' }
FSPlannedPayment >> isInvoiced [

	^ isInvoiced
]

{ #category : 'initialization' }
FSPlannedPayment >> setDate: aDate amount: aMoney invoiced: aBoolean [

	date := aDate.
	amount := aMoney.
	isInvoiced := aBoolean
]
