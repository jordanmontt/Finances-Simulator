"
I am the Plan page: the contract payments still to come, and the values the plan uses (months of the emergency fund, the apartment goal, the tax rate of invoiced payments, the tax categories, the adaptation months and the projection dates).

The plan values are filled from the settings once, so a change elsewhere never overwrites what the user is typing; Save checks every value and changes the settings in one go.
"
Class {
	#name : 'FSPlanPresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'paymentsTable',
		'paymentDateInput',
		'paymentCurrencyList',
		'paymentAmountInput',
		'invoicedCheckBox',
		'addPaymentButton',
		'removePaymentButton',
		'emergencyMonthsInput',
		'goalInput',
		'taxRateInput',
		'taxCategoriesInput',
		'adaptationMonthsInput',
		'projectionDatesInput',
		'saveButton'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'actions' }
FSPlanPresenter >> addPayment [
	"Add the payment typed in the form, or say which value cannot be read"

	| parser payment |
	parser := FSInputParser new.
	payment := [
		           FSPlannedPayment
			           on: (parser dateFrom: paymentDateInput text)
			           amount: (FSMoney amount: (parser decimalFrom: paymentAmountInput text) currency: paymentCurrencyList selectedItem)
			           invoiced: invoicedCheckBox state ]
		           on: FSInvalidInput
		           do: [ :error | ^ self reportError: error messageText ].
	self clearMessage.
	paymentDateInput text: ''.
	paymentAmountInput text: ''.
	finances addPlannedPayment: payment
]

{ #category : 'testing' }
FSPlanPresenter >> canRemovePayment [

	^ removePaymentButton isEnabled
]

{ #category : 'accessing' }
FSPlanPresenter >> cellsOf: aPlannedPayment [

	^ {
		  (self dayNameOf: aPlannedPayment date).
		  aPlannedPayment amount printString.
		  (aPlannedPayment isInvoiced
			   ifTrue: [ 'Yes' ]
			   ifFalse: [ 'No' ]) }
]

{ #category : 'initialization' }
FSPlanPresenter >> connectPresenters [

	paymentsTable whenSelectionChangedDo: [ self updateRemovePaymentButton ].
	super connectPresenters
]

{ #category : 'layout' }
FSPlanPresenter >> defaultLayout [
	"The plan rows are direct children of its column: nested in a box that does not expand, Spec's Morphic boxes give them no height"

	| planColumn |
	planColumn := SpBoxLayout newTopToBottom
		              spacing: 4;
		              add: (self headingLabel: 'Plan') expand: false;
		              add: (self detailLabel: 'The goals, the taxes and the dates the Summary and the charts use') expand: false;
		              yourself.
	self planTitles doWithIndex: [ :title :index |
		planColumn
			add: (self row: title with: (self planInputs at: index)) expand: false;
			add: (self detailLabel: (self planHints at: index)) expand: false ].
	planColumn
		add: (SpBoxLayout newLeftToRight
			 spacing: 8;
			 vAlignCenter;
			 add: saveButton expand: false;
			 add: (self detailLabel: 'Nothing changes until you save. Every value is checked first.');
			 yourself)
		expand: false;
		add: messageLabel expand: false.
	^ SpBoxLayout newLeftToRight
		  borderWidth: 16;
		  spacing: 32;
		  add: (SpBoxLayout newTopToBottom
			   spacing: 8;
			   add: (self section: 'Payments still to come' explained: 'The contract payments not received yet' with: paymentsTable);
			   add: (SpBoxLayout newLeftToRight
				    spacing: 4;
				    add: paymentDateInput;
				    add: paymentCurrencyList width: 70;
				    add: paymentAmountInput;
				    yourself)
			   expand: false;
			   add: (SpBoxLayout newLeftToRight
				    spacing: 8;
				    vAlignCenter;
				    add: invoicedCheckBox;
				    add: addPaymentButton expand: false;
				    add: removePaymentButton expand: false;
				    yourself)
			   expand: false;
			   yourself);
		  add: planColumn;
		  yourself
]

{ #category : 'updating' }
FSPlanPresenter >> fillPlanInputs [
	"Show the plan values of the settings, in the form Save reads back"

	| settings |
	settings := finances settings.
	emergencyMonthsInput text: settings emergencyFundMonths printString.
	goalInput text: (settings apartmentGoal amount printShowingDecimalPlaces: 2).
	taxRateInput text: (settings maximumTaxRate * 100 printShowingDecimalPlaces: 2).
	taxCategoriesInput text: (', ' join: settings taxCategories).
	adaptationMonthsInput text: (', ' join: (settings adaptationMonths collect: [ :each | each asDate yyyymmdd first: 7 ])).
	projectionDatesInput text: (', ' join: (settings projectionDates collect: [ :each | each yyyymmdd ]))
]

{ #category : 'initialization' }
FSPlanPresenter >> initializePresenters [

	paymentsTable := self newTable.
	paymentsTable
		addColumn: (self column: 'Date' width: 110 evaluated: [ :each | (self cellsOf: each) at: 1 ]);
		addColumn: (self numberColumn: 'Amount' width: 120 evaluated: [ :each | (self cellsOf: each) at: 2 ]);
		addColumn: (self column: 'Invoiced' evaluated: [ :each | (self cellsOf: each) at: 3 ]).
	paymentDateInput := self newTextInput
		                    placeholder: 'Date, 28/02/2027';
		                    yourself.
	paymentCurrencyList := self newDropList
		                       display: [ :each | each printString ];
		                       items: {
			                       FSCurrency eur.
			                       FSCurrency usd };
		                       yourself.
	paymentAmountInput := self newTextInput
		                      placeholder: 'Amount';
		                      yourself.
	invoicedCheckBox := self newCheckBox
		                    label: 'Invoiced (pays taxes)';
		                    state: true;
		                    yourself.
	addPaymentButton := self newMainButton
		                    label: 'Add payment';
		                    action: [ self addPayment ];
		                    yourself.
	removePaymentButton := self newButton
		                       label: 'Remove selected';
		                       help: 'Remove the selected payment';
		                       action: [ self removeSelectedPayment ];
		                       yourself.
	emergencyMonthsInput := self newTextInput.
	goalInput := self newTextInput.
	taxRateInput := self newTextInput.
	taxCategoriesInput := self newTextInput.
	adaptationMonthsInput := self newTextInput.
	projectionDatesInput := self newTextInput.
	saveButton := self newMainButton
		              label: 'Save plan';
		              help: 'Check every plan value and use them all; nothing changes until you save';
		              action: [ self savePlan ];
		              yourself.
	self newMessageLabel.
	self fillPlanInputs
]

{ #category : 'accessing' }
FSPlanPresenter >> paymentRows [

	^ paymentsTable items
]

{ #category : 'accessing' }
FSPlanPresenter >> planHints [
	"What each plan value means, in the order of planTitles"

	^ #( 'Kept aside first, before saving for the apartment: this many months of average spending'
	     'What you save for the apartment, beyond the emergency fund' 'Kept from every invoiced contract payment for taxes'
	     'The Money Manager categories that are taxes: left out of the average spending'
	     'Unusual first months left out of the average spending, like 2026-10'
	     'The dates the Summary projects your net worth to, such as the end of the year and of the contract' )
]

{ #category : 'accessing' }
FSPlanPresenter >> planInputs [

	^ {
		  emergencyMonthsInput.
		  goalInput.
		  taxRateInput.
		  taxCategoriesInput.
		  adaptationMonthsInput.
		  projectionDatesInput }
]

{ #category : 'accessing' }
FSPlanPresenter >> planTexts [

	^ self planInputs collect: [ :each | each text asString ]
]

{ #category : 'accessing' }
FSPlanPresenter >> planTitles [

	^ #( 'Emergency fund, months of spending' 'Apartment goal, USD' 'Taxes on invoiced payments, %' 'Tax categories' 'Adaptation months'
	     'Projection dates' )
]

{ #category : 'simulating' }
FSPlanPresenter >> pressAddPayment [

	addPaymentButton click
]

{ #category : 'simulating' }
FSPlanPresenter >> pressRemovePayment [

	removePaymentButton click
]

{ #category : 'simulating' }
FSPlanPresenter >> pressSave [

	saveButton click
]

{ #category : 'updating' }
FSPlanPresenter >> refresh [

	paymentsTable items: finances plannedPayments.
	self updateRemovePaymentButton
]

{ #category : 'actions' }
FSPlanPresenter >> removeSelectedPayment [

	finances removePlannedPayment: paymentsTable selectedItem
]

{ #category : 'actions' }
FSPlanPresenter >> savePlan [
	"Check every plan value, then change the settings in one go; or say which value cannot be read"

	| parser months goal taxRate categories adaptationMonths dates |
	parser := FSInputParser new.
	[
		months := parser wholeNumberFrom: emergencyMonthsInput text.
		goal := FSMoney usd: (parser decimalFrom: goalInput text).
		taxRate := (parser decimalFrom: taxRateInput text) / 100.
		categories := parser listFrom: taxCategoriesInput text.
		adaptationMonths := (parser listFrom: adaptationMonthsInput text) collect: [ :each | parser monthFrom: each ].
		dates := (parser listFrom: projectionDatesInput text) collect: [ :each | parser dateFrom: each ].
		dates ifEmpty: [ FSInvalidInput signal: 'Give at least one projection date' ] ]
		on: FSInvalidInput
		do: [ :error | ^ self reportError: error messageText ].
	finances changeSettings: [ :settings |
		settings
			emergencyFundMonths: months;
			apartmentGoal: goal;
			maximumTaxRate: taxRate;
			taxCategories: categories;
			adaptationMonths: adaptationMonths;
			projectionDates: dates ].
	self reportDone: 'Plan saved: the Summary and the charts use it now.'
]

{ #category : 'simulating' }
FSPlanPresenter >> selectPaymentAt: anIndex [

	paymentsTable selectIndex: anIndex
]

{ #category : 'simulating' }
FSPlanPresenter >> typeEmergencyMonths: months goal: goal taxRate: taxRate taxCategories: categories adaptationMonths: adaptationMonths projectionDates: dates [

	emergencyMonthsInput text: months.
	goalInput text: goal.
	taxRateInput text: taxRate.
	taxCategoriesInput text: categories.
	adaptationMonthsInput text: adaptationMonths.
	projectionDatesInput text: dates
]

{ #category : 'simulating' }
FSPlanPresenter >> typePaymentDate: aDate amount: anAmount invoiced: aBoolean [

	paymentDateInput text: aDate.
	paymentAmountInput text: anAmount.
	invoicedCheckBox state: aBoolean
]

{ #category : 'updating' }
FSPlanPresenter >> updateRemovePaymentButton [

	removePaymentButton enabled: paymentsTable selectedItem isNotNil
]
