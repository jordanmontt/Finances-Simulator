Class {
	#name : 'FSExchangePageTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'exchange'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'helpers' }
FSExchangePageTest >> addInvoiceOfTotal: aString [
	"Type an invoice of 15 January 2027 for 9,500 euros in the form, and add it"

	self inWindow: [
		exchange
			typeDate: '15/01/2027'
			amount: '9500'
			officialRate: '13,05'
			bankRate: '11,51'
			total: aString
			discounts: '0'.
		exchange pressAdd ]
]

{ #category : 'helpers' }
FSExchangePageTest >> earnInWindow: aNumber [

	self inWindow: [ self earn: aNumber on: (Date year: 2027 month: 1 day: 15) ]
]

{ #category : 'running' }
FSExchangePageTest >> setUp [

	super setUp.
	exchange := FSExchangePage on: finances.
	self showInWindow: exchange
]

{ #category : 'running' }
FSExchangePageTest >> tearDown [

	space close.
	exchange stopListening.
	super tearDown
]

{ #category : 'tests' }
FSExchangePageTest >> testATotalAboveTheExpectedOneSaysMore [

	self earnInWindow: 109400.
	self addInvoiceOfTotal: '109.400,00'.
	self assert: (exchange warningTexts first value includesSubstring: '(55.00 BOB more)')
]

{ #category : 'tests' }
FSExchangePageTest >> testAddAnInvoice [

	self addInvoiceOfTotal: '109.345,00'.
	self assert: finances conversions size equals: 2.
	self assert: exchange rows first date equals: (Date year: 2027 month: 1 day: 15).
	self assert: exchange cardValues equals: #( '32,669 BOB' '11.508 BOB per EUR' '2' ).
	self assert: exchange cardDetails equals: #( '11.66 % of the official value · in 2026: 18,039 BOB · in 2027: 14,630 BOB'
		   'After its cut, for each unit sold' '30 Nov 2026 to 15 Jan 2027' )
]

{ #category : 'tests' }
FSExchangePageTest >> testAddingSaysWhatWasAdded [

	self addInvoiceOfTotal: '109.345,00'.
	self assert: exchange messageText equals: 'Invoice of 15 Jan 2027 added.'.
	self deny: exchange messageIsAnError
]

{ #category : 'tests' }
FSExchangePageTest >> testFormIsClearedAfterAdding [

	self addInvoiceOfTotal: '109.345,00'.
	self assert: exchange formTexts equals: #( '' '' '' '' '' '0' )
]

{ #category : 'tests' }
FSExchangePageTest >> testInvalidInputShowsWhy [

	self addInvoiceOfTotal: 'abc'.
	self assert: exchange messageText equals: '"abc" is not a number'.
	self assert: exchange messageIsAnError.
	self assert: finances conversions size equals: 1
]

{ #category : 'tests' }
FSExchangePageTest >> testInvoiceInDollars [

	self inWindow: [ exchange selectCurrencyNamed: 'USD' ].
	self addInvoiceOfTotal: '109.345,00'.
	self assert: (exchange cellsOf: exchange rows first) second equals: '9,500.00 USD'
]

{ #category : 'tests' }
FSExchangePageTest >> testInvoiceThatDoesNotAddUpIsReported [

	self earnInWindow: 100000.
	self addInvoiceOfTotal: '100.000,00'.
	self assert: exchange warningsTitleText equals: 'Check 1 invoice'.
	self assert: exchange warningTexts equals: { ('15 Jan 2027 · The numbers don''t add up'
		 ->
		 '9,500.00 EUR × 11.51 − 0.00 BOB discounts = 109,345.00 BOB, but the total typed is 100,000.00 BOB (9,345.00 BOB less). Check the rate and the total on the paper.') }
]

{ #category : 'tests' }
FSExchangePageTest >> testInvoiceWithoutIncomeIsReported [

	self addInvoiceOfTotal: '109.345,00'.
	self assert: exchange showsWarnings.
	self assert: exchange warningsTitleText equals: 'Check 1 invoice'.
	self assert: exchange warningTexts equals: { ('15 Jan 2027 · No income in Money Manager'
		 ->
		 'The app looks for an income of 109,345.00 BOB on 15 Jan 2027 and finds none. Add it in Money Manager, or fix its date or amount there.') }
]

{ #category : 'tests' }
FSExchangePageTest >> testNoWarningWhenTheInvoiceMatchesAnIncome [

	self deny: exchange showsWarnings.
	self assert: exchange warningTexts isEmpty.
	self deny: (exchange rowHasWarning: exchange rows first)
]

{ #category : 'tests' }
FSExchangePageTest >> testOneInvoiceCanHaveTwoWarnings [

	self addInvoiceOfTotal: '100.000,00'.
	self assert: exchange warningsTitleText equals: 'Check 1 invoice'.
	self
		assert: (exchange warningTexts collect: [ :each | each key ])
		equals: #( '15 Jan 2027 · No income in Money Manager' '15 Jan 2027 · The numbers don''t add up' )
]

{ #category : 'tests' }
FSExchangePageTest >> testRemoveTheSelectedInvoice [

	self deny: exchange canRemove.
	self inWindow: [ exchange selectInvoiceAt: 1 ].
	self assert: exchange canRemove.
	self inWindow: [ exchange pressRemove ].
	self assert: finances conversions isEmpty.
	self assert: exchange rows isEmpty.
	self assert: exchange listedRowCount equals: 0.
	self deny: exchange canRemove.
	self assert: exchange cardValues equals: #( '0 BOB' '—' '0' ).
	self assert: exchange cardDetails equals: #( 'No invoices yet' 'No invoices yet' 'Add the first one below' )
]

{ #category : 'tests' }
FSExchangePageTest >> testRowsWithAWarningAreMarked [

	self addInvoiceOfTotal: '109.345,00'.
	self assert: exchange warningsTitleText equals: 'Check 1 invoice'.
	self assert: (exchange rowHasWarning: exchange rows first).
	self deny: (exchange rowHasWarning: exchange rows last)
]

{ #category : 'tests' }
FSExchangePageTest >> testShowsTheInvoices [

	self assert: exchange rows size equals: 1.
	self assert: exchange listedRowCount equals: 1.
	self
		assert: (exchange cellsOf: exchange rows first)
		equals: #( '30 Nov 2026' '12,000.00 EUR' '13.01027' '11.507' '138,084.00 BOB' '18,039.24 BOB' '11.55 %' )
]

{ #category : 'tests' }
FSExchangePageTest >> testStoppingEndsTheProcessOfTheCurrencySelect [

	| before page |
	before := Process allProcesses count: [ :each | each isTerminated not ].
	page := FSExchangePage on: finances.
	page stopListening.
	self assert: (Process allProcesses count: [ :each | each isTerminated not ]) equals: before
]

{ #category : 'tests' }
FSExchangePageTest >> testStopsListeningWhenAsked [

	| page |
	page := FSExchangePage on: finances.
	page stopListening.
	finances removeConversion: finances conversions first.
	self assert: page rows size equals: 1
]

{ #category : 'tests' }
FSExchangePageTest >> testTheNextAddReplacesTheError [

	self addInvoiceOfTotal: 'abc'.
	self addInvoiceOfTotal: '109.345,00'.
	self assert: exchange messageText equals: 'Invoice of 15 Jan 2027 added.'.
	self deny: exchange messageIsAnError
]

{ #category : 'tests' }
FSExchangePageTest >> testTheShareKeptIsABarBesideItsPercentage [
	"The invoice that kept the most fills its bar; the others, a share of it"

	self addInvoiceOfTotal: '109.345,00'.
	self assert: (exchange shareFractionOf: exchange rows first) equals: 1.
	self
		assert: (exchange shareFractionOf: exchange rows last)
		equals: exchange rows last bankCutRatio / exchange rows first bankCutRatio
]

{ #category : 'tests' }
FSExchangePageTest >> testTotals [

	self assert: exchange cardCaptions equals: #( 'The bank kept' 'It paid on average' 'Invoices' ).
	self assert: exchange cardValues equals: #( '18,039 BOB' '11.507 BOB per EUR' '1' ).
	self
		assert: exchange cardDetails
		equals: #( '11.55 % of the official value · in 2026: 18,039 BOB' 'After its cut, for each unit sold'
		   '30 Nov 2026' )
]

{ #category : 'tests' }
FSExchangePageTest >> testTwoWarningsAreCounted [

	self addInvoiceOfTotal: '109.345,00'.
	self addInvoiceOfTotal: '109.345,00'.
	self assert: exchange warningsTitleText equals: 'Check 2 invoices'.
	self assert: exchange warningTexts size equals: 2
]
