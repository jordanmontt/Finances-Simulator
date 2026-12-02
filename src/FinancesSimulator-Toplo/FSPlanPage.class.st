"
I am the Plan page: the contract payments still to come, and the values the plan uses (months of the emergency fund, the apartment goal, the tax rate of invoiced payments, the tax categories, the adaptation months and the projection dates), each with a line saying what it means.

The plan values are filled from the settings once, so a change elsewhere never overwrites what the user is typing; Save plan checks every value and changes the settings in one go.
"
Class {
	#name : 'FSPlanPage',
	#superclass : 'FSPage',
	#instVars : [
		'paymentsList',
		'payments',
		'paymentDateInput',
		'paymentCurrencySelect',
		'paymentAmountInput',
		'invoicedCheckbox',
		'addPaymentButton',
		'removePaymentButton',
		'paymentMessage',
		'planInputs',
		'saveButton',
		'planMessage'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'accessing' }
FSPlanPage class >> title [

	^ 'Plan'
]

{ #category : 'payments' }
FSPlanPage >> addPayment [
	"Add the payment typed in the form, or say which value cannot be read"

	| parser payment |
	parser := FSInputParser new.
	payment := [
		           FSPlannedPayment
			           on: (parser dateFrom: paymentDateInput text asString)
			           amount:
			           (FSMoney
				            amount: (parser decimalFrom: paymentAmountInput text asString)
				            currency: (self currencyOf: paymentCurrencySelect))
			           invoiced: invoicedCheckbox isChecked ]
		           on: FSInvalidInput
		           do: [ :error | ^ self say: error messageText on: paymentMessage isError: true ].
	self paymentInputs do: [ :each | each text: '' ].
	finances addPlannedPayment: payment.
	self say: 'Payment of ' , (self dayNameOf: payment date) , ' added.' on: paymentMessage isError: false
]

{ #category : 'accessing' }
FSPlanPage >> canRemovePayment [

	^ removePaymentButton isEnabled
]

{ #category : 'rows' }
FSPlanPage >> cellsOf: aPlannedPayment [

	^ {
		  (self dayNameOf: aPlannedPayment date).
		  aPlannedPayment amount printString.
		  (aPlannedPayment isInvoiced
			   ifTrue: [ 'Yes, pays taxes' ]
			   ifFalse: [ 'No' ]) }
]

{ #category : 'plan' }
FSPlanPage >> fillPlanInputs [
	"Show the plan values of the settings, in the form Save plan reads back"

	| settings |
	settings := finances settings.
	{
		settings emergencyFundMonths printString.
		(settings apartmentGoal amount printShowingDecimalPlaces: 2).
		(settings maximumTaxRate * 100 printShowingDecimalPlaces: 2).
		(', ' join: settings taxCategories).
		(', ' join: (settings adaptationMonths collect: [ :each | each asDate yyyymmdd first: 7 ])).
		(', ' join: (settings projectionDates collect: [ :each | each yyyymmdd ])) }
		with: planInputs
		do: [ :text :input | input text: text ]
]

{ #category : 'initialization' }
FSPlanPage >> initializeParts [

	payments := #(  ).
	paymentsList := ToListElement new
		                useScrollbar: true;
		                nodeBuilder: [ :node :payment :holder | node addChild: (self newRowOf: payment) ];
		                yourself.
	paymentsList addEventHandlerOn: ToListPrimarySelectionChangedEvent do: [ :event | self updateRemovePaymentButton ].
	paymentDateInput := self newInputWithPlaceholder: '28/02/2027'.
	paymentCurrencySelect := self newCurrencySelect.
	paymentAmountInput := self newInputWithPlaceholder: '9.500,00'.
	invoicedCheckbox := ToCheckbox new
		                    label: (ToLabel text: 'Invoiced, so it pays taxes');
		                    checked: true;
		                    yourself.
	addPaymentButton := ToButton new
		                    labelText: 'Add payment';
		                    clickAction: [ self addPayment ];
		                    yourself.
	addPaymentButton addStamp: #primary.
	removePaymentButton := ToButton new
		                       labelText: 'Remove selected';
		                       clickAction: [ self removeSelectedPayment ];
		                       yourself.
	paymentMessage := FSLabel detail: ''.
	planInputs := self planCaptions collect: [ :each | self newInputWithPlaceholder: '' ].
	saveButton := ToButton new
		              labelText: 'Save plan';
		              clickAction: [ self savePlan ];
		              yourself.
	saveButton addStamp: #primary.
	planMessage := FSLabel detail: ''.
	self fillPlanInputs.
	self addChild: (self fillingRowOf: {
		 (self newPaymentsCard
			  constraintsDo: [ :c | c vertical matchParent ];
			  yourself).
		 (self newPlanCard
			  constraintsDo: [ :c | c vertical matchParent ];
			  yourself) })
]

{ #category : 'accessing' }
FSPlanPage >> listedPaymentCount [

	^ paymentsList dataAccessor size
]

{ #category : 'initialization' }
FSPlanPage >> newPaymentsCard [

	^ (self cardWith: {
		   self newPaymentsHeader.
		   (self rowOfCells: {
			    (FSLabel caption: 'Date').
			    (FSLabel caption: 'Amount').
			    (FSLabel caption: 'Invoiced') }).
		   paymentsList.
		   (FSLabel heading: 'Add a payment').
		   (self formRowOf: {
			    (self field: 'Date' with: paymentDateInput).
			    (self field: 'Currency' with: paymentCurrencySelect).
			    (self field: 'Amount' with: paymentAmountInput) }).
		   (ToElement new
			    layout: (BlLinearLayout horizontal interspace: 16) alignCenterLeft;
			    constraintsDo: [ :c |
				    c horizontal matchParent.
				    c vertical fitContent ];
			    addChildren: {
				    invoicedCheckbox.
				    addPaymentButton };
			    yourself).
		   paymentMessage })
		  layout: (BlLinearLayout vertical interspace: 8);
		  yourself
]

{ #category : 'initialization' }
FSPlanPage >> newPaymentsHeader [
	"What the table shows, and on the right the button that removes the chosen payment"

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
					   (FSLabel heading: 'Payments still to come').
					   (FSLabel detail: 'The contract payments not received yet; the invoiced ones pay taxes') };
				   yourself).
			  removePaymentButton };
		  yourself
]

{ #category : 'initialization' }
FSPlanPage >> newPlanCard [
	"Each plan value under its name, with a line saying what it means; then Save plan, and what saving does"

	| fields |
	fields := (1 to: planInputs size) collect: [ :index |
		          (self field: (self planCaptions at: index) with: (planInputs at: index))
			          addChild: ((FSLabel detail: (self planHints at: index))
				           beMultiLine;
				           constraintsDo: [ :c | c horizontal matchParent ];
				           yourself);
			          yourself ].
	^ self cardWith: {
		  (FSLabel heading: 'Plan').
		  (FSLabel detail: 'The goals, the taxes and the dates the Summary and the charts use') } , fields , {
			  (ToElement new
				   layout: (BlLinearLayout horizontal interspace: 12) alignCenterLeft;
				   constraintsDo: [ :c |
					   c horizontal matchParent.
					   c vertical fitContent ];
				   addChildren: {
					   saveButton.
					   ((FSLabel detail: self saveHint)
						    beMultiLine;
						    constraintsDo: [ :c | c horizontal matchParent ];
						    yourself) };
				   yourself).
			  planMessage }
]

{ #category : 'rows' }
FSPlanPage >> newRowOf: aPlannedPayment [

	^ self rowOfCells: ((self cellsOf: aPlannedPayment) collect: [ :each | FSLabel body: each ])
]

{ #category : 'payments' }
FSPlanPage >> paymentInputs [

	^ {
		  paymentDateInput.
		  paymentAmountInput }
]

{ #category : 'accessing' }
FSPlanPage >> paymentMessageIsAnError [

	^ paymentMessage colorToken = #'fs-color-loss'
]

{ #category : 'accessing' }
FSPlanPage >> paymentMessageText [

	^ paymentMessage string
]

{ #category : 'accessing' }
FSPlanPage >> paymentRows [

	^ payments
]

{ #category : 'accessing' }
FSPlanPage >> paymentTexts [

	^ self paymentInputs collect: [ :each | each text asString ]
]

{ #category : 'plan' }
FSPlanPage >> planCaptions [

	^ #( 'Emergency fund, months of spending' 'Apartment goal, USD' 'Taxes on invoiced payments, %' 'Tax categories' 'Adaptation months'
	     'Projection dates' )
]

{ #category : 'plan' }
FSPlanPage >> planHints [
	"What each plan value means and how to type it, in the order of planCaptions"

	^ #( 'Kept aside first, before saving for the apartment: this many months of average spending. A whole number, like 6'
	     'What you save for the apartment, beyond the emergency fund. Like 80000'
	     'Kept from every invoiced contract payment for taxes. Like 25'
	     'The Money Manager categories that are taxes: left out of the average spending. Separated by commas'
	     'Unusual first months left out of the average spending. Like 2026-10, 11/2026'
	     'The dates the Summary projects your net worth to, such as the end of the year and of the contract. Like 2027-10-31, 31/12/2027' )
]

{ #category : 'accessing' }
FSPlanPage >> planMessageIsAnError [

	^ planMessage colorToken = #'fs-color-loss'
]

{ #category : 'accessing' }
FSPlanPage >> planMessageText [

	^ planMessage string
]

{ #category : 'accessing' }
FSPlanPage >> planTexts [

	^ planInputs collect: [ :each | each text asString ]
]

{ #category : 'simulating' }
FSPlanPage >> pressAddPayment [

	self press: addPaymentButton
]

{ #category : 'simulating' }
FSPlanPage >> pressRemovePayment [

	self press: removePaymentButton
]

{ #category : 'simulating' }
FSPlanPage >> pressSave [

	self press: saveButton
]

{ #category : 'updating' }
FSPlanPage >> refresh [
	"Only the payments: the plan values keep what is being typed until it is saved"

	payments := finances plannedPayments.
	paymentsList dataAccessor removeAll.
	paymentsList dataAccessor addAll: payments.
	self updateRemovePaymentButton
]

{ #category : 'payments' }
FSPlanPage >> removeSelectedPayment [

	finances removePlannedPayment: (payments at: paymentsList selectionModel selectedIndexes first)
]

{ #category : 'rows' }
FSPlanPage >> rowOfCells: someLabels [
	"The date on the left of its column, the amount on the right of its, then whether it is invoiced"

	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 16) alignCenterLeft;
		  padding: (BlInsets
			   top: 4
			   left: 0
			   bottom: 4
			   right: 16);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  (self cellOf: someLabels first width: 100 alignedRight: false).
			  (self cellOf: someLabels second width: 120 alignedRight: true).
			  someLabels third };
		  yourself
]

{ #category : 'plan' }
FSPlanPage >> saveHint [

	^ 'Nothing changes until you save. Every value is checked first; if one cannot be read, none changes.'
]

{ #category : 'plan' }
FSPlanPage >> savePlan [
	"Check every plan value, then change the settings in one go; or say which value cannot be read"

	| parser texts months goal taxRate categories adaptationMonths dates |
	parser := FSInputParser new.
	texts := self planTexts.
	[
		months := parser wholeNumberFrom: (texts at: 1).
		goal := FSMoney usd: (parser decimalFrom: (texts at: 2)).
		taxRate := (parser decimalFrom: (texts at: 3)) / 100.
		categories := parser listFrom: (texts at: 4).
		adaptationMonths := (parser listFrom: (texts at: 5)) collect: [ :each | parser monthFrom: each ].
		dates := (parser listFrom: (texts at: 6)) collect: [ :each | parser dateFrom: each ].
		dates ifEmpty: [ FSInvalidInput signal: 'Give at least one projection date' ] ]
		on: FSInvalidInput
		do: [ :error | ^ self say: error messageText on: planMessage isError: true ].
	finances changeSettings: [ :settings |
		settings
			emergencyFundMonths: months;
			apartmentGoal: goal;
			maximumTaxRate: taxRate;
			taxCategories: categories;
			adaptationMonths: adaptationMonths;
			projectionDates: dates ].
	self say: 'Plan saved: the Summary and the charts use it now.' on: planMessage isError: false
]

{ #category : 'simulating' }
FSPlanPage >> selectCurrencyNamed: aString [

	self selectCurrencyNamed: aString in: paymentCurrencySelect
]

{ #category : 'simulating' }
FSPlanPage >> selectPaymentAt: anIndex [

	paymentsList selecter selectOnlyIndex: anIndex
]

{ #category : 'updating' }
FSPlanPage >> stopListening [

	super stopListening.
	self stopFilterOf: paymentCurrencySelect
]

{ #category : 'simulating' }
FSPlanPage >> typeEmergencyMonths: months goal: goal taxRate: taxRate taxCategories: categories adaptationMonths: adaptationMonths projectionDates: dates [

	{
		months.
		goal.
		taxRate.
		categories.
		adaptationMonths.
		dates } with: planInputs do: [ :text :input | input text: text ]
]

{ #category : 'simulating' }
FSPlanPage >> typePaymentDate: aDate amount: anAmount invoiced: aBoolean [

	paymentDateInput text: aDate.
	paymentAmountInput text: anAmount.
	invoicedCheckbox checked: aBoolean
]

{ #category : 'updating' }
FSPlanPage >> updateRemovePaymentButton [

	removePaymentButton enabled: paymentsList selectionModel selectedIndexes isNotEmpty
]
