"
I test how typed numbers and dates are read.
"
Class {
	#name : 'FSInputParserTest',
	#superclass : 'TestCase',
	#instVars : [
		'parser'
	],
	#category : 'FinancesSimulator-Model-Tests-Input',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Input'
}

{ #category : 'running' }
FSInputParserTest >> setUp [

	super setUp.
	parser := FSInputParser new
]

{ #category : 'tests' }
FSInputParserTest >> testDayMonthYearDate [

	self assert: (parser dateFrom: '30/11/2026') equals: (Date year: 2026 month: 11 day: 30).
	self assert: (parser dateFrom: '5/2/2027') equals: (Date year: 2027 month: 2 day: 5)
]

{ #category : 'tests' }
FSInputParserTest >> testDecimalInTheInvoiceStyle [

	self assert: (parser decimalFrom: '13,01027') equals: 13.01027s5.
	self assert: (parser decimalFrom: '138.084,00') equals: 138084.
	self assert: (parser decimalFrom: ' 1.500 ') equals: 1.5s1
]

{ #category : 'tests' }
FSInputParserTest >> testDecimalThatIsNotANumberIsInvalid [

	self should: [ parser decimalFrom: '' ] raise: FSInvalidInput.
	self should: [ parser decimalFrom: 'abc' ] raise: FSInvalidInput.
	self should: [ parser decimalFrom: '1.2.3' ] raise: FSInvalidInput.
	self should: [ parser decimalFrom: '12a' ] raise: FSInvalidInput
]

{ #category : 'tests' }
FSInputParserTest >> testDecimalWithDot [

	self assert: (parser decimalFrom: '138084.00') equals: 138084.
	self assert: (parser decimalFrom: '11.507') equals: 11.507s3.
	self assert: (parser decimalFrom: '11.507') class equals: ScaledDecimal
]

{ #category : 'tests' }
FSInputParserTest >> testDecimalWithoutFraction [

	self assert: (parser decimalFrom: '12000') equals: 12000.
	self assert: (parser decimalFrom: '-45') equals: -45
]

{ #category : 'tests' }
FSInputParserTest >> testInvalidInputSaysWhatWasExpected [

	[ parser decimalFrom: 'abc' ]
		on: FSInvalidInput
		do: [ :error | self assert: error messageText equals: '"abc" is not a number' ]
]

{ #category : 'tests' }
FSInputParserTest >> testIsoDate [

	self assert: (parser dateFrom: '2026-11-30') equals: (Date year: 2026 month: 11 day: 30)
]

{ #category : 'tests' }
FSInputParserTest >> testList [

	self assert: (parser listFrom: ' Impuestos, IVA ,, ') equals: #( 'Impuestos' 'IVA' )
]

{ #category : 'tests' }
FSInputParserTest >> testMonth [

	self assert: (parser monthFrom: '2026-10') equals: (Month year: 2026 month: 10).
	self assert: (parser monthFrom: ' 10/2026 ') equals: (Month year: 2026 month: 10)
]

{ #category : 'tests' }
FSInputParserTest >> testWholeNumber [

	self assert: (parser wholeNumberFrom: ' 6 ') equals: 6.
	self assert: (parser wholeNumberFrom: '0') equals: 0
]

{ #category : 'tests' }
FSInputParserTest >> testWrongDateIsInvalid [

	self should: [ parser dateFrom: '' ] raise: FSInvalidInput.
	self should: [ parser dateFrom: 'yesterday' ] raise: FSInvalidInput.
	self should: [ parser dateFrom: '2026-13-01' ] raise: FSInvalidInput.
	self should: [ parser dateFrom: '31/02/2027' ] raise: FSInvalidInput
]

{ #category : 'tests' }
FSInputParserTest >> testWrongMonthIsInvalid [

	self should: [ parser monthFrom: '' ] raise: FSInvalidInput.
	self should: [ parser monthFrom: 'October' ] raise: FSInvalidInput.
	self should: [ parser monthFrom: '2026-13' ] raise: FSInvalidInput.
	[ parser monthFrom: 'October' ]
		on: FSInvalidInput
		do: [ :error | self assert: error messageText equals: '"October" is not a month like 2026-10 or 10/2026' ]
]

{ #category : 'tests' }
FSInputParserTest >> testWrongWholeNumberIsInvalid [

	self should: [ parser wholeNumberFrom: 'six' ] raise: FSInvalidInput.
	self should: [ parser wholeNumberFrom: '-1' ] raise: FSInvalidInput.
	[ parser wholeNumberFrom: '2,5' ]
		on: FSInvalidInput
		do: [ :error | self assert: error messageText equals: '"2,5" is not a whole number' ]
]
