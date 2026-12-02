"
I am the Exchange page: the bank's invoices for buying the user's foreign currency, how much the bank kept on each and per year, and a form to copy a new invoice. I warn about invoices whose income is not among the imported movements and about totals that do not match the amount at the bank rate.
"
Class {
	#name : 'FSExchangePresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'table',
		'warningsLabel',
		'dateInput',
		'currencyList',
		'amountInput',
		'officialRateInput',
		'bankRateInput',
		'totalInput',
		'discountsInput',
		'addButton',
		'removeButton',
		'messageLabel',
		'cards'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'actions' }
FSExchangePresenter >> addInvoice [
	"Add the invoice typed in the form, or say which value cannot be read"

	| parser conversion |
	parser := FSInputParser new.
	conversion := [
		              FSBankConversion
			              on: (parser dateFrom: dateInput text)
			              foreignAmount: (FSMoney amount: (parser decimalFrom: amountInput text) currency: currencyList selectedItem)
			              officialRate: (parser decimalFrom: officialRateInput text)
			              bankRate: (parser decimalFrom: bankRateInput text)
			              total: (FSMoney bob: (parser decimalFrom: totalInput text))
			              discounts: (FSMoney bob: (parser decimalFrom: discountsInput text)) ]
		              on: FSInvalidInput
		              do: [ :error | ^ messageLabel label: error messageText ].
	messageLabel label: ''.
	self clearForm.
	finances addConversion: conversion
]

{ #category : 'testing' }
FSExchangePresenter >> canRemove [

	^ removeButton isEnabled
]

{ #category : 'accessing' }
FSExchangePresenter >> cardCaptions [

	^ cards collect: [ :each | each captionText ]
]

{ #category : 'accessing' }
FSExchangePresenter >> cardDetails [

	^ cards collect: [ :each | each detailText ]
]

{ #category : 'accessing' }
FSExchangePresenter >> cardValues [

	^ cards collect: [ :each | each valueText ]
]

{ #category : 'accessing' }
FSExchangePresenter >> cellsOf: aConversion [

	^ {
		  (self dayNameOf: aConversion date).
		  aConversion foreignAmount printString.
		  (FSRate stringOf: aConversion officialRate).
		  (FSRate stringOf: aConversion bankRate).
		  aConversion total printString.
		  aConversion bankCut printString.
		  ((aConversion bankCutRatio * 100 printShowingDecimalPlaces: 2) , ' %') }
]

{ #category : 'actions' }
FSExchangePresenter >> clearForm [

	self formInputs do: [ :each | each text: '' ].
	discountsInput text: '0'
]

{ #category : 'initialization' }
FSExchangePresenter >> connectPresenters [

	table whenSelectionChangedDo: [ self updateRemoveButton ].
	super connectPresenters
]

{ #category : 'descriptions' }
FSExchangePresenter >> cutPerYearDescription [
	"Like In 2026: 18,039 BOB · in 2027: 14,630 BOB"

	| years |
	years := (finances conversions collect: [ :each | each date year ] as: Set) asArray sort.
	^ (' · ' join: (years collect: [ :year | 'in ' , year printString , ': ' , (finances bankCutIn: year) wholeString ])) capitalized
]

{ #category : 'layout' }
FSExchangePresenter >> defaultLayout [
	"The rows of the form are direct children of the page: nested in a box that does not expand, Spec's Morphic boxes give them no height"

	^ SpBoxLayout newTopToBottom
		  borderWidth: 16;
		  spacing: 8;
		  add: (self cardsLayoutOf: cards) expand: false;
		  add: warningsLabel expand: false;
		  add: (self section: 'Invoices' explained: 'What the bank paid for each payment, newest first' with: table);
		  add: (SpBoxLayout newLeftToRight
			   add: removeButton expand: false;
			   yourself)
		  expand: false;
		  add: (SpBoxLayout newTopToBottom
			   spacing: 4;
			   add: (self headingLabel: 'New invoice') expand: false;
			   add:
				   (self detailLabel:
					    'Copied by hand from the bank''s paper, "Compra Moneda Extranjera". Numbers can be typed as on it, 138.084,00')
			   expand: false;
			   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 4;
			   add: dateInput;
			   add: currencyList width: 70;
			   add: amountInput;
			   add: officialRateInput;
			   add: bankRateInput;
			   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 4;
			   add: totalInput;
			   add: discountsInput;
			   add: addButton expand: false;
			   yourself)
		  expand: false;
		  add: messageLabel expand: false;
		  yourself
]

{ #category : 'descriptions' }
FSExchangePresenter >> effectiveRatesDescription [
	"Like 11.507 BOB per EUR, one per currency sold"

	| currencies |
	currencies := (finances conversions collect: [ :each | each currency ] as: Set) asArray sort: [ :a :b | a code <= b code ].
	^ ' · ' join: (currencies collect: [ :currency |
		   ((finances effectiveRateFor: currency) printShowingDecimalPlaces: 3) , ' BOB per ' , currency printString ])
]

{ #category : 'private' }
FSExchangePresenter >> formInputs [

	^ {
		  dateInput.
		  amountInput.
		  officialRateInput.
		  bankRateInput.
		  totalInput.
		  discountsInput }
]

{ #category : 'accessing' }
FSExchangePresenter >> formTexts [

	^ self formInputs collect: [ :each | each text asString ] as: Array
]

{ #category : 'initialization' }
FSExchangePresenter >> initializePresenters [

	cards := (1 to: 3) collect: [ :each | self instantiate: FSCardPresenter ].
	table := self newTable.
	table
		addColumn: (self column: 'Date' width: 100 evaluated: [ :each | (self cellsOf: each) at: 1 ]);
		addColumn: (self numberColumn: 'Amount' width: 120 evaluated: [ :each | (self cellsOf: each) at: 2 ]);
		addColumn: (self numberColumn: 'Official rate' width: 100 evaluated: [ :each | (self cellsOf: each) at: 3 ]);
		addColumn: (self numberColumn: 'Bank rate' width: 90 evaluated: [ :each | (self cellsOf: each) at: 4 ]);
		addColumn: (self numberColumn: 'Received' width: 140 evaluated: [ :each | (self cellsOf: each) at: 5 ]);
		addColumn: (self numberColumn: 'Bank kept' width: 130 evaluated: [ :each | (self cellsOf: each) at: 6 ]);
		addColumn: (self numberColumn: 'Kept' width: 80 evaluated: [ :each | (self cellsOf: each) at: 7 ]);
		addColumn: self fillerColumn.
	warningsLabel := self newLabel
		                 addStyle: 'fsError';
		                 yourself.
	dateInput := self newTextInput
		             placeholder: 'Date, 30/11/2026';
		             yourself.
	currencyList := self newDropList
		                display: [ :each | each printString ];
		                items: {
			                FSCurrency eur.
			                FSCurrency usd };
		                yourself.
	amountInput := self newTextInput
		               placeholder: 'Amount';
		               yourself.
	officialRateInput := self newTextInput
		                     placeholder: 'Official rate';
		                     yourself.
	bankRateInput := self newTextInput
		                 placeholder: 'Bank rate';
		                 yourself.
	totalInput := self newTextInput
		              placeholder: 'Total, BOB';
		              yourself.
	discountsInput := self newTextInput
		                  placeholder: 'Discounts, BOB';
		                  text: '0';
		                  yourself.
	addButton := self newButton
		             label: 'Add invoice';
		             action: [ self addInvoice ];
		             yourself.
	removeButton := self newButton
		                label: 'Remove selected';
		                help: 'Remove the selected invoice';
		                action: [ self removeSelectedInvoice ];
		                yourself.
	messageLabel := self newLabel
		                addStyle: 'fsError';
		                yourself
]

{ #category : 'accessing' }
FSExchangePresenter >> messageText [

	^ messageLabel label
]

{ #category : 'descriptions' }
FSExchangePresenter >> mismatchWarningOf: aConversion [

	^ String streamContents: [ :stream |
		  stream << 'The invoice of ' << aConversion date yyyymmdd << ' does not add up: ' << aConversion foreignAmount printString
		  << ' at ' << (FSRate stringOf: aConversion bankRate) << ', less ' << aConversion discounts printString << ' of discounts, is '
		  << aConversion expectedTotal printString << ', not ' << aConversion total printString << '.' ]
]

{ #category : 'descriptions' }
FSExchangePresenter >> periodOf: someConversions [

	| first last |
	first := self dayNameOf: someConversions first date.
	last := self dayNameOf: someConversions last date.
	first = last ifTrue: [ ^ first ].
	^ first , ' to ' , last
]

{ #category : 'simulating' }
FSExchangePresenter >> pressAdd [

	addButton click
]

{ #category : 'simulating' }
FSExchangePresenter >> pressRemove [

	removeButton click
]

{ #category : 'updating' }
FSExchangePresenter >> refresh [

	table items: finances conversions reversed.
	self refreshCards.
	warningsLabel label: self warningsDescription.
	self updateRemoveButton
]

{ #category : 'updating' }
FSExchangePresenter >> refreshCards [

	| conversions |
	conversions := finances conversions.
	(cards at: 1)
		caption: 'The bank kept';
		value: finances totalBankCut wholeString.
	(cards at: 2) caption: 'It paid on average'.
	(cards at: 3)
		caption: 'Invoices';
		value: conversions size printString.
	conversions ifEmpty: [
		(cards at: 1) detail: 'No invoices yet'.
		(cards at: 2)
			value: '—';
			detail: 'No invoices yet'.
		^ (cards at: 3) detail: 'Add the first one below' ].
	(cards at: 1) detail: self cutPerYearDescription.
	(cards at: 2)
		value: self effectiveRatesDescription;
		detail: 'After its cut, for each unit sold'.
	(cards at: 3) detail: (self periodOf: conversions)
]

{ #category : 'actions' }
FSExchangePresenter >> removeSelectedInvoice [

	finances removeConversion: table selectedItem
]

{ #category : 'accessing' }
FSExchangePresenter >> rows [

	^ table items
]

{ #category : 'simulating' }
FSExchangePresenter >> selectCurrencyNamed: aString [

	currencyList selectItem: (FSCurrency fromCode: aString)
]

{ #category : 'simulating' }
FSExchangePresenter >> selectInvoiceAt: anIndex [

	table selectIndex: anIndex
]

{ #category : 'simulating' }
FSExchangePresenter >> typeDate: aDate amount: anAmount officialRate: anOfficialRate bankRate: aBankRate total: aTotal discounts: someDiscounts [

	{
		aDate.
		anAmount.
		anOfficialRate.
		aBankRate.
		aTotal.
		someDiscounts } with: self formInputs do: [ :text :input | input text: text ]
]

{ #category : 'descriptions' }
FSExchangePresenter >> unmatchedWarningOf: aConversion [

	^ String streamContents: [ :stream |
		  stream << 'No income of ' << aConversion total printString << ' on ' << aConversion date yyyymmdd
		  << ' among the movements: check the Money Manager import.' ]
]

{ #category : 'updating' }
FSExchangePresenter >> updateRemoveButton [

	removeButton enabled: table selectedItem isNotNil
]

{ #category : 'descriptions' }
FSExchangePresenter >> warningsDescription [
	"Invoices whose income is not among the movements, and invoices whose numbers do not add up"

	^ String cr join: (finances unmatchedConversions collect: [ :each | self unmatchedWarningOf: each ])
		  , (finances conversions reject: [ :each | each isConsistent ] thenCollect: [ :each | self mismatchWarningOf: each ])
]

{ #category : 'accessing' }
FSExchangePresenter >> warningsText [

	^ warningsLabel label
]
