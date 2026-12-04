"
I read the Banco Central de Bolivia's daily rates, as the GitHub Action of this repository keeps them (bcb-rates.csv on the rates branch: date, currency, bolivianos per unit), into reference rates (FSReferenceRate). See docs/CURRENCIES.md.
"
Class {
	#name : 'FSBcbRates',
	#superclass : 'Object',
	#category : 'FinancesSimulator-Model-Exchange',
	#package : 'FinancesSimulator-Model',
	#tag : 'Exchange'
}

{ #category : 'reading' }
FSBcbRates class >> exactNumberIn: aString [
	"An exact number with the decimals it was written with, like 12.03s2: rates are never Floats"

	| parts decimals |
	parts := $. split: aString.
	decimals := parts size = 1
		            ifTrue: [ '' ]
		            ifFalse: [ parts second ].
	^ (parts first , decimals) asInteger / (10 raisedTo: decimals size) asScaledDecimal: decimals size
]

{ #category : 'reading' }
FSBcbRates class >> rateOfLine: aString [

	| fields |
	fields := $, split: aString.
	^ FSRate
		  referenceOn: (Date readFrom: fields first pattern: 'yyyy-mm-dd')
		  from: (FSCurrency fromCode: fields second)
		  to: FSCurrency bob
		  value: (self exactNumberIn: fields third)
]

{ #category : 'reading' }
FSBcbRates class >> ratesIn: aString [
	"The reference rates of the file's lines"

	| lines |
	lines := aString lines.
	(lines isNotEmpty and: [ lines first = 'date,currency,bob_per_unit' ]) ifFalse: [
		FSInvalidInput signal: 'The BCB rates downloaded are not the file they should be' ].
	^ lines allButFirst reject: [ :each | each isEmpty ] thenCollect: [ :each | self rateOfLine: each ]
]
