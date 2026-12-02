"
I tell what day today is. Tests replace me with a clock fixed on a date, so every answer that depends on today is repeatable.
"
Class {
	#name : 'FSClock',
	#superclass : 'Object',
	#category : 'FinancesSimulator-Model-Core',
	#package : 'FinancesSimulator-Model',
	#tag : 'Core'
}

{ #category : 'accessing' }
FSClock >> today [

	^ Date today
]
