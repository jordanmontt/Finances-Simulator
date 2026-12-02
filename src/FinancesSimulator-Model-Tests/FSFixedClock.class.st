"
I am a clock stopped on a date, for tests.
"
Class {
	#name : 'FSFixedClock',
	#superclass : 'FSClock',
	#instVars : [
		'date'
	],
	#category : 'FinancesSimulator-Model-Tests-Support',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
FSFixedClock class >> on: aDate [

	^ self new setDate: aDate
]

{ #category : 'initialization' }
FSFixedClock >> setDate: aDate [

	date := aDate
]

{ #category : 'accessing' }
FSFixedClock >> today [

	^ date
]
