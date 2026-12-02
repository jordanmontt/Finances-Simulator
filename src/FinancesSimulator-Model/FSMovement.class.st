"
I am a movement of money on a date, as Money Manager records it: an income, an expense or a transfer between two accounts. My subclasses say how I change the balance of an account.
"
Class {
	#name : 'FSMovement',
	#superclass : 'Object',
	#instVars : [
		'date',
		'note'
	],
	#category : 'FinancesSimulator-Model-Movements',
	#package : 'FinancesSimulator-Model',
	#tag : 'Movements'
}

{ #category : 'exporting' }
FSMovement >> csvFieldsWith: anExporter [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
FSMovement >> date [

	^ date
]

{ #category : 'balances' }
FSMovement >> effectOn: anAccount [
	"Answer how I change the balance of anAccount, in its currency"

	^ self subclassResponsibility
]

{ #category : 'initialization' }
FSMovement >> initialize [

	super initialize.
	note := ''
]

{ #category : 'testing' }
FSMovement >> involves: anAccount [

	^ self subclassResponsibility
]

{ #category : 'testing' }
FSMovement >> isExpense [

	^ false
]

{ #category : 'testing' }
FSMovement >> isIncome [

	^ false
]

{ #category : 'testing' }
FSMovement >> isTransfer [

	^ false
]

{ #category : 'accessing' }
FSMovement >> month [

	^ date month
]

{ #category : 'accessing' }
FSMovement >> note [

	^ note
]

{ #category : 'accessing' }
FSMovement >> note: aString [

	note := aString
]
