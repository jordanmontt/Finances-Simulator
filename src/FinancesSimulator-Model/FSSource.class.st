"
I say where a rate or a rule comes from, and on which date it was checked. Rates change, so the app shows me next to each of them.
"
Class {
	#name : 'FSSource',
	#superclass : 'Object',
	#instVars : [
		'url',
		'checkedOn'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'instance creation' }
FSSource class >> url: aString checkedOn: aDate [

	^ self new setUrl: aString checkedOn: aDate
]

{ #category : 'accessing' }
FSSource >> checkedOn [

	^ checkedOn
]

{ #category : 'printing' }
FSSource >> printOn: aStream [

	aStream << url << ' (checked ' << checkedOn yyyymmdd << ')'
]

{ #category : 'initialization' }
FSSource >> setUrl: aString checkedOn: aDate [

	url := aString.
	checkedOn := aDate
]

{ #category : 'accessing' }
FSSource >> url [

	^ url
]
