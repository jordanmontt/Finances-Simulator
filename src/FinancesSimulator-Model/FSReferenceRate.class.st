"
I am a rate published by the Banco Central de Bolivia, downloaded every day: a reference. On the same day, a rate the user typed (what they got) wins over me.
"
Class {
	#name : 'FSReferenceRate',
	#superclass : 'FSRate',
	#category : 'FinancesSimulator-Model-Exchange',
	#package : 'FinancesSimulator-Model',
	#tag : 'Exchange'
}

{ #category : 'testing' }
FSReferenceRate >> isReference [

	^ true
]
