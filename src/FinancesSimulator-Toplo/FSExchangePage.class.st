"
I am the Exchange page: the bank's invoices for buying the user's euros or dollars, what the bank kept on each and in all, and a form to copy a new invoice from the paper. I warn about invoices whose income is not among the movements and about invoices whose numbers do not add up, saying what to check.
"
Class {
	#name : 'FSExchangePage',
	#superclass : 'FSPage',
	#instVars : [
		'cards',
		'list',
		'rows',
		'warningsBox',
		'warningsTitle',
		'warningsList',
		'dateInput',
		'currencySelect',
		'amountInput',
		'officialRateInput',
		'bankRateInput',
		'totalInput',
		'discountsInput',
		'addButton',
		'removeButton',
		'messageLabel',
		'warnings'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'accessing' }
FSExchangePage class >> title [

	^ 'Exchange'
]

{ #category : 'form' }
FSExchangePage >> addInvoice [
	"Add the invoice typed in the form, or say which value cannot be read"

	| parser conversion |
	parser := FSInputParser new.
	conversion := [
		              FSBankConversion
			              on: (parser dateFrom: dateInput text asString)
			              foreignAmount: (FSMoney amount: (parser decimalFrom: amountInput text asString) currency: self selectedCurrency)
			              officialRate: (parser decimalFrom: officialRateInput text asString)
			              bankRate: (parser decimalFrom: bankRateInput text asString)
			              total: (FSMoney bob: (parser decimalFrom: totalInput text asString))
			              discounts: (FSMoney bob: (parser decimalFrom: discountsInput text asString)) ]
		              on: FSInvalidInput
		              do: [ :error | ^ self say: error messageText isError: true ].
	self clearForm.
	finances addConversion: conversion.
	self say: 'Invoice of ' , (self dayNameOf: conversion date) , ' added.' isError: false
]

{ #category : 'accessing' }
FSExchangePage >> canRemove [

	^ removeButton isEnabled
]

{ #category : 'accessing' }
FSExchangePage >> cardCaptions [

	^ cards collect: [ :each | each captionText ]
]

{ #category : 'accessing' }
FSExchangePage >> cardDetails [

	^ cards collect: [ :each | each detailText ]
]

{ #category : 'accessing' }
FSExchangePage >> cardValues [

	^ cards collect: [ :each | each valueText ]
]

{ #category : 'rows' }
FSExchangePage >> cellOf: aLabel width: aNumber alignedRight: aBoolean [

	| cellLayout |
	cellLayout := BlLinearLayout horizontal.
	aBoolean
		ifTrue: [ cellLayout alignCenterRight ]
		ifFalse: [ cellLayout alignCenterLeft ].
	^ ToElement new
		  layout: cellLayout;
		  constraintsDo: [ :c |
			  c horizontal exact: aNumber.
			  c vertical fitContent ];
		  addChild: aLabel;
		  yourself
]

{ #category : 'rows' }
FSExchangePage >> cellsOf: aConversion [

	^ {
		  (self dayNameOf: aConversion date).
		  aConversion foreignAmount printString.
		  (FSRate stringOf: aConversion officialRate).
		  (FSRate stringOf: aConversion bankRate).
		  aConversion total printString.
		  aConversion bankCut printString.
		  ((aConversion bankCutRatio * 100 printShowingDecimalPlaces: 2) , ' %') }
]

{ #category : 'form' }
FSExchangePage >> clearForm [

	self formInputs do: [ :each | each text: '' ].
	discountsInput text: '0'
]

{ #category : 'rows' }
FSExchangePage >> columnWidths [
	"Of the date and the numbers; the share kept takes the rest"

	^ #( 96 116 84 74 128 112 )
]

{ #category : 'form' }
FSExchangePage >> currencies [

	^ {
		  FSCurrency eur.
		  FSCurrency usd }
]

{ #category : 'texts' }
FSExchangePage >> cutPerYearDescription [
	"Like in 2026: 18,039 BOB · in 2027: 14,630 BOB"

	| years |
	years := (finances conversions collect: [ :each | each date year ] as: Set) asArray sort.
	^ ' · ' join: (years collect: [ :year | 'in ' , year printString , ': ' , (finances bankCutIn: year) wholeString ])
]

{ #category : 'texts' }
FSExchangePage >> effectiveRatesDescription [
	"Like 11.507 BOB per EUR, one per currency sold"

	| sold |
	sold := (finances conversions collect: [ :each | each currency ] as: Set) asArray sort: [ :a :b | a code <= b code ].
	^ ' · ' join: (sold collect: [ :currency |
		   ((finances effectiveRateFor: currency) printShowingDecimalPlaces: 3) , ' BOB per ' , currency printString ])
]

{ #category : 'initialization' }
FSExchangePage >> field: aCaption with: anInput [

	^ ToElement new
		  layout: (BlLinearLayout vertical interspace: 4);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  (FSLabel caption: aCaption).
			  anInput };
		  yourself
]

{ #category : 'form' }
FSExchangePage >> formInputs [

	^ {
		  dateInput.
		  amountInput.
		  officialRateInput.
		  bankRateInput.
		  totalInput.
		  discountsInput }
]

{ #category : 'initialization' }
FSExchangePage >> formRowOf: someFields [
	"Fields side by side, sharing the width; the button sits on the line of the inputs, not of their captions"

	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 12) alignBottomLeft;
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: someFields;
		  yourself
]

{ #category : 'accessing' }
FSExchangePage >> formTexts [

	^ self formInputs collect: [ :each | each text asString ]
]

{ #category : 'initialization' }
FSExchangePage >> initializeForm [

	dateInput := self newInputWithPlaceholder: '30/11/2026'.
	currencySelect := self newCurrencySelect.
	amountInput := self newInputWithPlaceholder: '12.000,00'.
	officialRateInput := self newInputWithPlaceholder: '13,01027'.
	bankRateInput := self newInputWithPlaceholder: '11,507'.
	totalInput := self newInputWithPlaceholder: '138.084,00'.
	discountsInput := self newInputWithPlaceholder: '0'.
	discountsInput text: '0'.
	addButton := ToButton new
		             labelText: 'Add invoice';
		             clickAction: [ self addInvoice ];
		             yourself.
	addButton addStamp: #primary.
	removeButton := ToButton new
		                labelText: 'Remove selected';
		                clickAction: [ self removeSelectedInvoice ];
		                yourself.
	messageLabel := FSLabel detail: ''
]

{ #category : 'initialization' }
FSExchangePage >> initializeParts [

	rows := #(  ).
	warnings := IdentityDictionary new.
	cards := (1 to: 3) collect: [ :each | FSCardElement new ].
	list := ToListElement new
		        useScrollbar: true;
		        nodeBuilder: [ :node :conversion :holder | node addChild: (self newRowOf: conversion) ];
		        yourself.
	list addEventHandlerOn: ToListPrimarySelectionChangedEvent do: [ :event | self updateRemoveButton ].
	self initializeWarnings.
	self initializeForm.
	self addChildren: {
		(self rowOf: cards).
		self newInvoicesCard.
		warningsBox.
		self newFormCard }
]

{ #category : 'initialization' }
FSExchangePage >> initializeWarnings [

	warningsTitle := (FSLabel text: '' size: 13 colorToken: #'fs-color-warning-text')
		                 bold;
		                 yourself.
	warningsList := ToElement new
		                layout: (BlLinearLayout vertical interspace: 8);
		                constraintsDo: [ :c |
			                c horizontal matchParent.
			                c vertical fitContent ];
		                yourself.
	warningsBox := ToElement new
		               layout: (BlLinearLayout vertical interspace: 8);
		               padding: (BlInsets
			                top: 10
			                left: 14
			                bottom: 10
			                right: 14);
		               constraintsDo: [ :c |
			               c horizontal matchParent.
			               c vertical fitContent ];
		               addChildren: {
			               warningsTitle.
			               warningsList };
		               defaultSkin: FSWarningSkin new;
		               yourself
]

{ #category : 'accessing' }
FSExchangePage >> listedRowCount [

	^ list dataAccessor size
]

{ #category : 'accessing' }
FSExchangePage >> messageIsAnError [

	^ messageLabel colorToken = #'fs-color-loss'
]

{ #category : 'accessing' }
FSExchangePage >> messageText [

	^ messageLabel string
]

{ #category : 'warnings' }
FSExchangePage >> mismatchWarningOf: aConversion [
	"Like 9,500.00 EUR × 11.51 − 0.00 BOB discounts = 109,345.00 BOB, but the total typed is 100,000.00 BOB (9,345.00 BOB less)"

	| difference |
	difference := (aConversion total - aConversion expectedTotal) amount.
	^ (self dayNameOf: aConversion date) , ' · The numbers don''t add up' -> (String streamContents: [ :stream |
		   stream << aConversion foreignAmount printString << ' × ' << (FSRate stringOf: aConversion bankRate) << ' − '
		   << aConversion discounts printString << ' discounts = ' << aConversion expectedTotal printString
		   << ', but the total typed is ' << aConversion total printString << ' (' << (FSMoney bob: difference abs) printString
		   << (difference negative
			    ifTrue: [ ' less' ]
			    ifFalse: [ ' more' ]) << '). Check the rate and the total on the paper.' ])
]

{ #category : 'initialization' }
FSExchangePage >> newCurrencySelect [

	| select |
	select := ToSingleSelectElement new.
	select
		filtrable: false;
		dataViewBuilder: [ :view :currency | view addChild: (ToLabel text: currency printString) ];
		constraintsDo: [ :c | c horizontal matchParent ].
	select popupListElement nodeBuilder: [ :node :currency :holder | node addChild: (ToLabel text: currency printString) ].
	select popupListElement dataAccessor addAll: self currencies.
	select selecter selectIndex: 1.
	^ select
]

{ #category : 'initialization' }
FSExchangePage >> newFormCard [

	^ ToElement new
		  layout: (BlLinearLayout vertical interspace: 8);
		  padding: (BlInsets
			   top: 12
			   left: 14
			   bottom: 12
			   right: 14);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  (FSLabel heading: 'Add an invoice').
			  (FSLabel detail: 'Copied by hand from the bank''s paper. Type the numbers as on it (138.084,00) or with a dot (11.507).').
			  (self formRowOf: {
				   (self field: 'Date' with: dateInput).
				   (self field: 'Currency' with: currencySelect).
				   (self field: 'Amount' with: amountInput).
				   (self field: 'Official rate' with: officialRateInput) }).
			  (self formRowOf: {
				   (self field: 'Bank rate' with: bankRateInput).
				   (self field: 'Total, BOB' with: totalInput).
				   (self field: 'Discounts, BOB' with: discountsInput).
				   (ToElement new
					    layout: BlLinearLayout horizontal;
					    constraintsDo: [ :c |
						    c horizontal matchParent.
						    c vertical fitContent ];
					    addChild: addButton;
					    yourself) }).
			  messageLabel };
		  defaultSkin: FSCardSkin new;
		  yourself
]

{ #category : 'initialization' }
FSExchangePage >> newInputWithPlaceholder: aString [

	^ ToTextField new
		  placeholderText: aString;
		  constraintsDo: [ :c | c horizontal matchParent ];
		  yourself
]

{ #category : 'initialization' }
FSExchangePage >> newInvoicesCard [
	"The invoices on a card, under their header; the card takes the height the page has left"

	^ ToElement new
		  layout: (BlLinearLayout vertical interspace: 8);
		  padding: (BlInsets
			   top: 12
			   left: 14
			   bottom: 12
			   right: 14);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical matchParent ];
		  addChildren: {
			  self newInvoicesHeader.
			  (self
				   tableRowWith: self newNoMark
				   cells: (#( 'Date' 'Amount' 'Official rate' 'Bank rate' 'Received' 'Bank kept' ) collect: [ :each | FSLabel caption: each ])
				   share: (FSLabel caption: 'Share kept')).
			  list };
		  defaultSkin: FSCardSkin new;
		  yourself
]

{ #category : 'initialization' }
FSExchangePage >> newInvoicesHeader [
	"What the table shows, and on the right the button that removes the chosen invoice"

	^ ToElement new
		  layout: BlLinearLayout horizontal alignCenterLeft;
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  (ToElement new
				   layout: (BlLinearLayout vertical interspace: 2);
				   constraintsDo: [ :c |
					   c horizontal matchParent.
					   c vertical fitContent ];
				   addChildren: {
					   (FSLabel heading: 'Invoices').
					   (FSLabel detail: 'Copied from the bank''s "Compra Moneda Extranjera", newest first') };
				   yourself).
			  removeButton };
		  yourself
]

{ #category : 'rows' }
FSExchangePage >> newMarkOf: aConversion [
	"An amber mark on an invoice with a warning"

	(self rowHasWarning: aConversion) ifFalse: [ ^ self newNoMark ].
	^ ToElement new
		  extent: 16 @ 16;
		  layout: BlFrameLayout new;
		  addChild: ((FSLabel text: '!' size: 11 colorToken: #'fs-color-warning-text')
			   bold;
			   constraintsDo: [ :c |
				   c frame horizontal alignCenter.
				   c frame vertical alignCenter ];
			   yourself);
		  defaultSkin: FSWarningSkin new;
		  yourself
]

{ #category : 'rows' }
FSExchangePage >> newNoMark [

	^ ToElement new
		  extent: 16 @ 16;
		  yourself
]

{ #category : 'rows' }
FSExchangePage >> newRowOf: aConversion [

	| cells |
	cells := self cellsOf: aConversion.
	^ self
		  tableRowWith: (self newMarkOf: aConversion)
		  cells: ((cells first: 6) collect: [ :each | FSLabel body: each ])
		  share: (self newShareOf: aConversion text: cells last)
]

{ #category : 'rows' }
FSExchangePage >> newShareOf: aConversion text: aString [
	"A red bar, full for the invoice that kept the most, beside the percentage"

	| bar |
	bar := FSProgressBar new
		       barColorToken: #'fs-color-loss';
		       constraintsDo: [ :c | c horizontal exact: 100 ];
		       yourself.
	bar valueInPercentage: (((self shareFractionOf: aConversion) max: 0) min: 1) asFloat.
	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 8) alignCenterLeft;
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  bar.
			  (FSLabel body: aString) };
		  yourself
]

{ #category : 'warnings' }
FSExchangePage >> newWarningOf: aTitleAndExplanation [

	^ ToElement new
		  layout: (BlLinearLayout vertical interspace: 2);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  ((FSLabel text: aTitleAndExplanation key size: 13 colorToken: #'fs-color-warning-text')
				   bold;
				   yourself).
			  ((FSLabel text: aTitleAndExplanation value size: 13 colorToken: #'fs-color-warning-text')
				   beMultiLine;
				   constraintsDo: [ :c | c horizontal matchParent ];
				   yourself) };
		  yourself
]

{ #category : 'warnings' }
FSExchangePage >> noIncomeWarningOf: aConversion [

	| day |
	day := self dayNameOf: aConversion date.
	^ day , ' · No income in Money Manager' -> ('The app looks for an income of ' , aConversion total printString , ' on ' , day
	   , ' and finds none. Add it in Money Manager, or fix its date or amount there.')
]

{ #category : 'texts' }
FSExchangePage >> periodOf: someConversions [

	| first last |
	first := self dayNameOf: someConversions first date.
	last := self dayNameOf: someConversions last date.
	first = last ifTrue: [ ^ first ].
	^ first , ' to ' , last
]

{ #category : 'simulating' }
FSExchangePage >> pressAdd [

	addButton dispatchEvent: BlMouseUpEvent primary asClickEvent
]

{ #category : 'simulating' }
FSExchangePage >> pressRemove [

	removeButton dispatchEvent: BlMouseUpEvent primary asClickEvent
]

{ #category : 'updating' }
FSExchangePage >> refresh [
	"The warnings first: the rows of the list show which invoices have one"

	rows := finances conversions reversed.
	self refreshWarnings.
	list dataAccessor removeAll.
	list dataAccessor addAll: rows.
	self refreshCards.
	self updateRemoveButton
]

{ #category : 'updating' }
FSExchangePage >> refreshCards [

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
	(cards at: 1) detail:
		(finances totalBankCutRatio * 100 printShowingDecimalPlaces: 2) , ' % of the official value · ' , self cutPerYearDescription.
	(cards at: 2)
		value: self effectiveRatesDescription;
		detail: 'After its cut, for each unit sold'.
	(cards at: 3) detail: (self periodOf: conversions)
]

{ #category : 'updating' }
FSExchangePage >> refreshWarnings [
	"Each invoice with something to check, and in the box under the table what to check"

	| unmatched |
	unmatched := finances unmatchedConversions.
	warnings := IdentityDictionary new.
	rows do: [ :each |
		| found |
		found := self warningsOf: each among: unmatched.
		found ifNotEmpty: [ warnings at: each put: found ] ].
	warningsTitle text: 'Check ' , (self count: warnings size of: 'invoice').
	warningsList
		removeChildren;
		addChildren: (self warningTexts collect: [ :each | self newWarningOf: each ]).
	warningsBox visibility: (warnings isEmpty
		 ifTrue: [ BlVisibility gone ]
		 ifFalse: [ BlVisibility visible ])
]

{ #category : 'form' }
FSExchangePage >> removeSelectedInvoice [

	finances removeConversion: (rows at: list selectionModel selectedIndexes first)
]

{ #category : 'rows' }
FSExchangePage >> rowHasWarning: aConversion [

	^ warnings includesKey: aConversion
]

{ #category : 'accessing' }
FSExchangePage >> rows [

	^ rows
]

{ #category : 'form' }
FSExchangePage >> say: aString isError: aBoolean [
	"A message under the form, in red only for an error"

	messageLabel
		text: aString;
		colorToken: (aBoolean
			 ifTrue: [ #'fs-color-loss' ]
			 ifFalse: [ #'fs-color-text-secondary' ])
]

{ #category : 'simulating' }
FSExchangePage >> selectCurrencyNamed: aString [

	currencySelect selecter selectIndex: (self currencies findFirst: [ :each | each printString = aString ])
]

{ #category : 'simulating' }
FSExchangePage >> selectInvoiceAt: anIndex [

	list selecter selectOnlyIndex: anIndex
]

{ #category : 'form' }
FSExchangePage >> selectedCurrency [

	^ currencySelect popupListElement dataAccessor at: currencySelect selectionModel selectedIndexes first
]

{ #category : 'rows' }
FSExchangePage >> shareFractionOf: aConversion [
	"The share the bank kept on this invoice, as a part of the largest share kept"

	| largest |
	largest := (rows detectMax: [ :each | each bankCutRatio ]) bankCutRatio.
	largest <= 0 ifTrue: [ ^ 0 ].
	^ aConversion bankCutRatio / largest
]

{ #category : 'accessing' }
FSExchangePage >> showsWarnings [

	^ warningsBox visibility isVisible
]

{ #category : 'updating' }
FSExchangePage >> stopListening [

	super stopListening.
	self stopFilterOf: currencySelect
]

{ #category : 'rows' }
FSExchangePage >> tableRowWith: aMark cells: someLabels share: aShareElement [
	"A line of the table: the mark of a warning, the date on the left of its column, the numbers on the right of theirs, and the share kept"

	| cells |
	cells := someLabels
		         with: self columnWidths
		         collect: [ :label :width | self cellOf: label width: width alignedRight: label ~~ someLabels first ].
	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 10) alignCenterLeft;
		  padding: (BlInsets
			   top: 4
			   left: 0
			   bottom: 4
			   right: 16);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: { aMark } , cells , { (aShareElement
			   margin: (BlInsets left: 16);
			   yourself) };
		  yourself
]

{ #category : 'simulating' }
FSExchangePage >> typeDate: aDate amount: anAmount officialRate: anOfficialRate bankRate: aBankRate total: aTotal discounts: someDiscounts [

	{
		aDate.
		anAmount.
		anOfficialRate.
		aBankRate.
		aTotal.
		someDiscounts } with: self formInputs do: [ :text :input | input text: text ]
]

{ #category : 'updating' }
FSExchangePage >> updateRemoveButton [

	removeButton enabled: list selectionModel selectedIndexes isNotEmpty
]

{ #category : 'accessing' }
FSExchangePage >> warningTexts [
	"The title -> explanation of every warning, newest invoice first"

	^ rows flatCollect: [ :each | warnings at: each ifAbsent: [ #(  ) ] ]
]

{ #category : 'warnings' }
FSExchangePage >> warningsOf: aConversion among: someUnmatchedConversions [

	| found |
	found := OrderedCollection new.
	(someUnmatchedConversions includes: aConversion) ifTrue: [ found add: (self noIncomeWarningOf: aConversion) ].
	aConversion isConsistent ifFalse: [ found add: (self mismatchWarningOf: aConversion) ].
	^ found asArray
]

{ #category : 'accessing' }
FSExchangePage >> warningsTitleText [

	^ warningsTitle string
]
