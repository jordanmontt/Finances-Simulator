"
I test the Exchange page.
"
Class {
	#name : 'FSExchangePresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'exchange'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSExchangePresenterTest >> setUp [

	super setUp.
	exchange := self presenterOn: FSExchangePresenter
]

{ #category : 'tests' }
FSExchangePresenterTest >> testAddAnInvoice [

	self typeInvoiceOfTotal: '109.345,00'.
	exchange pressAdd.
	self assert: finances conversions size equals: 2.
	self assert: exchange rows first date equals: (Date year: 2027 month: 1 day: 15).
	self assert: exchange messageText equals: ''.
	self assert: exchange cardValues equals: #( '32,669 BOB' '11.508 BOB per EUR' '2' ).
	self
		assert: exchange cardDetails
		equals: #( 'In 2026: 18,039 BOB · in 2027: 14,630 BOB' 'After its cut, for each unit sold' '30 Nov 2026 to 15 Jan 2027' )
]

{ #category : 'tests' }
FSExchangePresenterTest >> testFormIsClearedAfterAdding [

	self typeInvoiceOfTotal: '109.345,00'.
	exchange pressAdd.
	self assert: exchange formTexts equals: #( '' '' '' '' '' '0' )
]

{ #category : 'tests' }
FSExchangePresenterTest >> testInvalidInputShowsWhy [

	self typeInvoiceOfTotal: 'abc'.
	exchange pressAdd.
	self assert: exchange messageText equals: '"abc" is not a number'.
	self assert: finances conversions size equals: 1
]

{ #category : 'tests' }
FSExchangePresenterTest >> testInvoiceInDollars [

	exchange selectCurrencyNamed: 'USD'.
	self typeInvoiceOfTotal: '109.345,00'.
	exchange pressAdd.
	self assert: (exchange cellsOf: exchange rows first) second equals: '9,500.00 USD'
]

{ #category : 'tests' }
FSExchangePresenterTest >> testInvoiceThatDoesNotAddUpIsReported [

	finances addMovement: (FSIncome
		 on: (Date year: 2027 month: 1 day: 15)
		 account: bisa
		 amount: (FSMoney bob: 100000)
		 category: 'Salary').
	self typeInvoiceOfTotal: '100.000,00'.
	exchange pressAdd.
	self
		assert: exchange warningsText
		equals:
		'The invoice of 2027-01-15 does not add up: 9,500.00 EUR at 11.51, less 0.00 BOB of discounts, is 109,345.00 BOB, not 100,000.00 BOB.'
]

{ #category : 'tests' }
FSExchangePresenterTest >> testInvoiceWithoutIncomeIsReported [

	self typeInvoiceOfTotal: '109.345,00'.
	exchange pressAdd.
	self
		assert: exchange warningsText
		equals: 'No income of 109,345.00 BOB on 2027-01-15 among the movements: check the Money Manager import.'
]

{ #category : 'tests' }
FSExchangePresenterTest >> testMessageIsClearedByTheNextAdd [

	self typeInvoiceOfTotal: 'abc'.
	exchange pressAdd.
	self typeInvoiceOfTotal: '109.345,00'.
	exchange pressAdd.
	self assert: exchange messageText equals: ''
]

{ #category : 'tests' }
FSExchangePresenterTest >> testNoWarningWhenTheInvoiceMatchesAnIncome [

	self assert: exchange warningsText equals: ''
]

{ #category : 'tests' }
FSExchangePresenterTest >> testRemoveTheSelectedInvoice [

	self deny: exchange canRemove.
	exchange selectInvoiceAt: 1.
	self assert: exchange canRemove.
	exchange pressRemove.
	self assert: finances conversions isEmpty.
	self assert: exchange rows isEmpty.
	self assert: exchange cardValues equals: #( '0 BOB' '—' '0' ).
	self assert: exchange cardDetails equals: #( 'No invoices yet' 'No invoices yet' 'Add the first one below' )
]

{ #category : 'tests' }
FSExchangePresenterTest >> testShowsTheInvoices [

	self assert: exchange rows size equals: 1.
	self
		assert: (exchange cellsOf: exchange rows first)
		equals: #( '30 Nov 2026' '12,000.00 EUR' '13.01027' '11.507' '138,084.00 BOB' '18,039.24 BOB' '11.55 %' )
]

{ #category : 'tests' }
FSExchangePresenterTest >> testTotals [

	self assert: exchange cardCaptions equals: #( 'The bank kept' 'It paid on average' 'Invoices' ).
	self assert: exchange cardValues equals: #( '18,039 BOB' '11.507 BOB per EUR' '1' ).
	self assert: exchange cardDetails equals: #( 'In 2026: 18,039 BOB' 'After its cut, for each unit sold'
	   '30 Nov 2026' )
]

{ #category : 'helpers' }
FSExchangePresenterTest >> typeInvoiceOfTotal: aString [
	"Fill the form with an invoice of 15 January 2027 for 9,500 euros"

	exchange
		typeDate: '15/01/2027'
		amount: '9500'
		officialRate: '13,05'
		bankRate: '11,51'
		total: aString
		discounts: '0'
]
