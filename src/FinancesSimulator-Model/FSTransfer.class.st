"
I am money moved between two of the user's accounts. When the accounts hold different currencies I am a currency exchange, and amountOut and amountIn differ in currency. I am neither income nor expense.
"
Class {
	#name : 'FSTransfer',
	#superclass : 'FSMovement',
	#instVars : [
		'fromAccount',
		'toAccount',
		'amountOut',
		'amountIn'
	],
	#category : 'FinancesSimulator-Model-Movements',
	#package : 'FinancesSimulator-Model',
	#tag : 'Movements'
}

{ #category : 'instance creation' }
FSTransfer class >> on: aDate from: anAccount to: anotherAccount amount: aMoney [

	^ self
		  on: aDate
		  from: anAccount
		  to: anotherAccount
		  amountOut: aMoney
		  amountIn: aMoney
]

{ #category : 'instance creation' }
FSTransfer class >> on: aDate from: anAccount to: anotherAccount amountOut: aMoney amountIn: anotherMoney [

	^ self new
		  setDate: aDate
		  from: anAccount
		  to: anotherAccount
		  amountOut: aMoney
		  amountIn: anotherMoney
]

{ #category : 'accessing' }
FSTransfer >> amountIn [

	^ amountIn
]

{ #category : 'accessing' }
FSTransfer >> amountOut [

	^ amountOut
]

{ #category : 'exporting' }
FSTransfer >> csvFieldsWith: anExporter [

	^ anExporter transferFieldsOf: self
]

{ #category : 'balances' }
FSTransfer >> effectOn: anAccount [

	anAccount == fromAccount ifTrue: [ ^ amountOut negated ].
	anAccount == toAccount ifTrue: [ ^ amountIn ].
	^ FSMoney zero: anAccount currency
]

{ #category : 'accessing' }
FSTransfer >> fromAccount [

	^ fromAccount
]

{ #category : 'testing' }
FSTransfer >> involves: anAccount [

	^ fromAccount = anAccount or: [ toAccount = anAccount ]
]

{ #category : 'testing' }
FSTransfer >> isTransfer [

	^ true
]

{ #category : 'accessing' }
FSTransfer >> rate [
	"Answer how many units of the received currency one unit sent was worth"

	^ amountIn amount / amountOut amount
]

{ #category : 'initialization' }
FSTransfer >> setDate: aDate from: anAccount to: anotherAccount amountOut: aMoney amountIn: anotherMoney [

	date := aDate.
	fromAccount := anAccount.
	toAccount := anotherAccount.
	amountOut := aMoney.
	amountIn := anotherMoney
]

{ #category : 'accessing' }
FSTransfer >> toAccount [

	^ toAccount
]

{ #category : 'accessing' }
FSTransfer >> typeName [

	^ 'Transfer'
]
