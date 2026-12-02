"
I am signalled when an operation mixes two amounts of different currencies.
"
Class {
	#name : 'FSCurrencyMismatch',
	#superclass : 'Error',
	#instVars : [
		'left',
		'right'
	],
	#category : 'FinancesSimulator-Model-Money',
	#package : 'FinancesSimulator-Model',
	#tag : 'Money'
}

{ #category : 'signalling' }
FSCurrencyMismatch class >> signalBetween: aCurrency and: anotherCurrency [

	^ self new
		  setLeft: aCurrency right: anotherCurrency;
		  signal
]

{ #category : 'accessing' }
FSCurrencyMismatch >> messageText [

	^ 'Cannot mix amounts in ' , left printString , ' and ' , right printString
]

{ #category : 'initialization' }
FSCurrencyMismatch >> setLeft: aCurrency right: anotherCurrency [

	left := aCurrency.
	right := anotherCurrency
]
