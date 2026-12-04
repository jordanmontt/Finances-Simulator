"
I am money in several currencies converted to one, to answer a question that needs one currency (how far a goal is): the converted money and the rates it took. Since rates change every day, I am an estimate, and the app shows the date of my rates beside me.
"
Class {
	#name : 'FSEstimate',
	#superclass : 'Object',
	#instVars : [
		'money',
		'rates'
	],
	#category : 'FinancesSimulator-Model-Exchange',
	#package : 'FinancesSimulator-Model',
	#tag : 'Exchange'
}

{ #category : 'instance creation' }
FSEstimate class >> money: aMoney rates: someRates [

	^ self new setMoney: aMoney rates: someRates
]

{ #category : 'accessing' }
FSEstimate >> date [
	"The date of my oldest rate: how old the estimate is"

	^ (rates detectMin: [ :each | each date ]) date
]

{ #category : 'testing' }
FSEstimate >> isConverted [

	^ rates isNotEmpty
]

{ #category : 'accessing' }
FSEstimate >> money [

	^ money
]

{ #category : 'printing' }
FSEstimate >> printOn: aStream [

	aStream
		nextPutAll: '~ ';
		print: money
]

{ #category : 'accessing' }
FSEstimate >> rates [
	"The rates the conversion took, by date"

	^ rates
]

{ #category : 'initialization' }
FSEstimate >> setMoney: aMoney rates: someRates [

	money := aMoney.
	rates := someRates
]
