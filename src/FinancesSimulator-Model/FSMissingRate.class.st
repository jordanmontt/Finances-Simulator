"
I am signalled when no rate converts between two currencies.
"
Class {
	#name : 'FSMissingRate',
	#superclass : 'Error',
	#instVars : [
		'from',
		'to'
	],
	#category : 'FinancesSimulator-Model-Exchange',
	#package : 'FinancesSimulator-Model',
	#tag : 'Exchange'
}

{ #category : 'signalling' }
FSMissingRate class >> signalFrom: aCurrency to: anotherCurrency [

	^ self new
		  setFrom: aCurrency to: anotherCurrency;
		  signal
]

{ #category : 'accessing' }
FSMissingRate >> messageText [

	^ 'No exchange rate converts ' , from printString , ' to ' , to printString
]

{ #category : 'initialization' }
FSMissingRate >> setFrom: aCurrency to: anotherCurrency [

	from := aCurrency.
	to := anotherCurrency
]
