"
I am an income or an expense: an amount on one account, filed under a Money Manager category and, optionally, a subcategory (empty when there is none).
"
Class {
	#name : 'FSCategorizedMovement',
	#superclass : 'FSMovement',
	#instVars : [
		'account',
		'amount',
		'category',
		'subcategory'
	],
	#category : 'FinancesSimulator-Model-Movements',
	#package : 'FinancesSimulator-Model',
	#tag : 'Movements'
}

{ #category : 'instance creation' }
FSCategorizedMovement class >> on: aDate account: anAccount amount: aMoney category: aString [

	^ self new
		  setDate: aDate
		  account: anAccount
		  amount: aMoney
		  category: aString
]

{ #category : 'accessing' }
FSCategorizedMovement >> account [

	^ account
]

{ #category : 'accessing' }
FSCategorizedMovement >> amount [

	^ amount
]

{ #category : 'accessing' }
FSCategorizedMovement >> category [

	^ category
]

{ #category : 'exporting' }
FSCategorizedMovement >> csvFieldsWith: anExporter [

	^ anExporter categorizedFieldsOf: self
]

{ #category : 'balances' }
FSCategorizedMovement >> effectOn: anAccount [

	anAccount == account ifFalse: [ ^ FSMoney zero: anAccount currency ].
	^ self signedAmount
]

{ #category : 'initialization' }
FSCategorizedMovement >> initialize [

	super initialize.
	subcategory := ''
]

{ #category : 'testing' }
FSCategorizedMovement >> involves: anAccount [

	^ account = anAccount
]

{ #category : 'initialization' }
FSCategorizedMovement >> setDate: aDate account: anAccount amount: aMoney category: aString [

	date := aDate.
	account := anAccount.
	amount := aMoney.
	category := aString
]

{ #category : 'balances' }
FSCategorizedMovement >> signedAmount [
	"Answer my amount with the sign it has on my account's balance"

	^ self subclassResponsibility
]

{ #category : 'accessing' }
FSCategorizedMovement >> subcategory [

	^ subcategory
]

{ #category : 'accessing' }
FSCategorizedMovement >> subcategory: aString [

	subcategory := aString
]

{ #category : 'accessing' }
FSCategorizedMovement >> typeName [

	^ self subclassResponsibility
]
