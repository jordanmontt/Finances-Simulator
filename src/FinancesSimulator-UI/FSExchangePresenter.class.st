"
I am the Exchange page: the bank's invoices for buying the user's foreign currency, how much the bank kept on each and per year, and a form to copy a new invoice. I warn about invoices whose income is not among the imported movements and about totals that do not match the amount at the bank rate.
"
Class {
	#name : 'FSExchangePresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'table',
		'totalLabel',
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
		'messageLabel'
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
FSExchangePresenter >> cellsOf: aConversion [

	^ {
		  aConversion date yyyymmdd.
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

{ #category : 'layout' }
FSExchangePresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 12;
		  spacing: 8;
		  add: totalLabel expand: false;
		  add: warningsLabel expand: false;
		  add: table;
		  add: (SpBoxLayout newLeftToRight
			   add: removeButton expand: false;
			   yourself)
		  expand: false;
		  add: (self card: 'New invoice (Compra Moneda Extranjera)' with: (SpBoxLayout newLeftToRight
			    spacing: 4;
			    add: dateInput;
			    add: currencyList width: 70;
			    add: amountInput;
			    add: officialRateInput;
			    add: bankRateInput;
			    add: totalInput;
			    add: discountsInput;
			    add: addButton expand: false;
			    yourself))
		  expand: false;
		  add: messageLabel expand: false;
		  yourself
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

	table := self newTable.
	#( 'Date' 'Amount' 'Official rate' 'Bank rate' 'Received' 'Bank kept' 'Kept' ) withIndexDo: [ :title :index |
		table addColumn: (SpStringTableColumn title: title evaluated: [ :each | (self cellsOf: each) at: index ]) ].
	totalLabel := self newValueLabel.
	warningsLabel := self newLabel
		                 displayColor: [ :text | Color red darker ];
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
		                displayColor: [ :text | Color red darker ];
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
	totalLabel label: self totalDescription.
	warningsLabel label: self warningsDescription.
	self updateRemoveButton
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

{ #category : 'descriptions' }
FSExchangePresenter >> totalDescription [

	| conversions years currencies |
	conversions := finances conversions.
	conversions ifEmpty: [ ^ 'No bank invoices yet.' ].
	years := (conversions collect: [ :each | each date year ] as: Set) asArray sort.
	currencies := (conversions collect: [ :each | each currency ] as: Set) asArray sort: [ :a :b | a code <= b code ].
	^ String streamContents: [ :stream |
		  stream << 'The bank kept ' << finances totalBankCut printString << ' in all'.
		  years do: [ :year | stream << ' · ' << year printString << ': ' << (finances bankCutIn: year) printString ].
		  currencies do: [ :currency |
			  stream << ' · it paid ' << ((finances effectiveRateFor: currency) printShowingDecimalPlaces: 3) << ' BOB per '
			  << currency printString ] ]
]

{ #category : 'accessing' }
FSExchangePresenter >> totalText [

	^ totalLabel label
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
