"
I am the Bolivian social housing rules (vivienda de interés social, DS 1842): the rate cap and the income a borrower needs, by the home's value in UFV, and the most an apartment can be worth.

Each band is { highest value in UFV. rate cap. income multiple. income multiple with a year of proven rent }: the income must be at least the multiple times the monthly payment.
"
Class {
	#name : 'FSSocialHousingRules',
	#superclass : 'Object',
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'accessing' }
FSSocialHousingRules >> apartmentLimit [
	"The most an apartment can be worth, in UFV, to be social housing"

	^ 400000
]

{ #category : 'private' }
FSSocialHousingRules >> bandOf: aValueInUfv [

	^ self bands detect: [ :each | aValueInUfv <= each first ]
]

{ #category : 'accessing' }
FSSocialHousingRules >> bands [

	^ {
		  {
			  255000.
			  (55 / 1000).
			  (5 / 2).
			  (111 / 50) }.
		  {
			  380000.
			  (6 / 100).
			  (57 / 20).
			  (5 / 2) }.
		  {
			  460000.
			  (65 / 1000).
			  (333 / 100).
			  (57 / 20) } }
]

{ #category : 'rules' }
FSSocialHousingRules >> incomeMultipleFor: aValueInUfv provenRent: aBoolean [
	"The monthly income must be at least this many times the monthly payment"

	| band |
	band := self bandOf: aValueInUfv.
	aBoolean ifTrue: [ ^ band fourth ].
	^ band third
]

{ #category : 'testing' }
FSSocialHousingRules >> isEligible: aValueInUfv [
	"Answer whether an apartment of this value can be social housing"

	^ aValueInUfv <= self apartmentLimit
]

{ #category : 'rules' }
FSSocialHousingRules >> rateCapFor: aValueInUfv [

	^ (self bandOf: aValueInUfv) second
]

{ #category : 'accessing' }
FSSocialHousingRules >> source [

	^ FSSource
		  url:
		  'https://www.bcb.gob.bo/webdocs/normativa/2013%20-%20DS%201842%20-%20R%C3%A9gimen%20Tasa%20Inter%C3%A9s%20Vivienda%20Social.pdf'
		  checkedOn: (Date year: 2026 month: 12 day: 2)
]
