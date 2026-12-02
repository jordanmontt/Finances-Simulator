Class {
	#name : 'FSPlanPageTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'plan'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'helpers' }
FSPlanPageTest >> addPaymentOn: aDate amount: anAmount invoiced: aBoolean [

	self inWindow: [
		plan typePaymentDate: aDate amount: anAmount invoiced: aBoolean.
		plan pressAddPayment ]
]

{ #category : 'helpers' }
FSPlanPageTest >> save [

	self inWindow: [ plan pressSave ]
]

{ #category : 'running' }
FSPlanPageTest >> setUp [

	super setUp.
	plan := FSPlanPage on: finances.
	self showInWindow: plan
]

{ #category : 'running' }
FSPlanPageTest >> tearDown [

	space close.
	plan stopListening.
	super tearDown
]

{ #category : 'tests' }
FSPlanPageTest >> testAPaymentInDollars [

	self inWindow: [ plan selectCurrencyNamed: 'USD' ].
	self addPaymentOn: '15/03/2027' amount: '9000' invoiced: true.
	self assert: (plan cellsOf: plan paymentRows second) second equals: '9,000.00 USD'
]

{ #category : 'tests' }
FSPlanPageTest >> testAddAPayment [

	self addPaymentOn: '15/03/2027' amount: '9000' invoiced: false.
	self assert: finances plannedPayments size equals: 4.
	self assert: (plan cellsOf: plan paymentRows second) equals: #( '15 Mar 2027' '9,000.00 EUR' 'No' ).
	self assert: plan paymentMessageText equals: 'Payment of 15 Mar 2027 added.'.
	self deny: plan paymentMessageIsAnError.
	self assert: plan paymentTexts equals: #( '' '' )
]

{ #category : 'tests' }
FSPlanPageTest >> testEveryPlanValueIsExplained [

	self assert: plan planCaptions size equals: 6.
	self assert: plan planHints size equals: 6.
	self
		assert: plan planHints last
		equals:
		'The dates the Summary projects your net worth to, such as the end of the year and of the contract. Like 2027-10-31, 31/12/2027'
]

{ #category : 'tests' }
FSPlanPageTest >> testInvalidPaymentShowsWhy [

	self addPaymentOn: 'next month' amount: '9000' invoiced: true.
	self assert: plan paymentMessageText equals: '"next month" is not a date like 2026-11-30 or 30/11/2026'.
	self assert: plan paymentMessageIsAnError.
	self assert: finances plannedPayments size equals: 3
]

{ #category : 'tests' }
FSPlanPageTest >> testInvalidPlanValueShowsWhyAndChangesNothing [

	self typePlanMonths: '2,5' goal: '60000' taxRate: '20'.
	self save.
	self assert: plan planMessageText equals: '"2,5" is not a whole number'.
	self assert: plan planMessageIsAnError.
	self assert: finances settings emergencyFundMonths equals: 6.
	self assert: finances settings apartmentGoal equals: (FSMoney usd: 80000)
]

{ #category : 'tests' }
FSPlanPageTest >> testPlanNeedsAProjectionDate [

	self inWindow: [
		plan
			typeEmergencyMonths: '6'
			goal: '80000'
			taxRate: '25'
			taxCategories: 'impuestos'
			adaptationMonths: ''
			projectionDates: ' , '.
		plan pressSave ].
	self assert: plan planMessageText equals: 'Give at least one projection date'.
	self assert: finances settings projectionDates size equals: 2
]

{ #category : 'tests' }
FSPlanPageTest >> testRemoveTheSelectedPayment [

	self deny: plan canRemovePayment.
	self inWindow: [ plan selectPaymentAt: 1 ].
	self assert: plan canRemovePayment.
	self inWindow: [ plan pressRemovePayment ].
	self assert: finances plannedPayments size equals: 2.
	self assert: plan paymentRows first date equals: (Date year: 2027 month: 6 day: 30).
	self deny: plan canRemovePayment
]

{ #category : 'tests' }
FSPlanPageTest >> testSaveThePlan [

	| settings |
	self typePlanMonths: '3' goal: '60000' taxRate: '20'.
	self save.
	settings := finances settings.
	self assert: settings emergencyFundMonths equals: 3.
	self assert: settings apartmentGoal equals: (FSMoney usd: 60000).
	self assert: settings maximumTaxRate equals: 1 / 5.
	self assert: settings taxCategories equals: #( 'impuestos' 'iva' ).
	self assert: settings adaptationMonths equals: {
		(Month year: 2026 month: 10).
		(Month year: 2026 month: 11) }.
	self assert: settings projectionDates equals: { (Date year: 2027 month: 6 day: 30) }.
	self assert: plan planMessageText equals: 'Plan saved: the Summary and the charts use it now.'.
	self deny: plan planMessageIsAnError
]

{ #category : 'tests' }
FSPlanPageTest >> testSavingIsExplained [

	self
		assert: plan saveHint
		equals: 'Nothing changes until you save. Every value is checked first; if one cannot be read, none changes.'
]

{ #category : 'tests' }
FSPlanPageTest >> testShowsThePlanValues [

	self assert: plan planTexts equals: #( '6' '80000.00' '25.00' 'impuesto, impuestos' '2026-10' '2026-12-31, 2027-10-31' )
]

{ #category : 'tests' }
FSPlanPageTest >> testShowsThePlannedPayments [

	self assert: plan paymentRows size equals: 3.
	self assert: plan listedPaymentCount equals: 3.
	self assert: (plan cellsOf: plan paymentRows first) equals: #( '28 Feb 2027' '9,500.00 EUR' 'Yes, pays taxes' )
]

{ #category : 'tests' }
FSPlanPageTest >> testStoppingEndsTheProcessOfTheCurrencySelect [

	| before page |
	before := Process allProcesses count: [ :each | each isTerminated not ].
	page := FSPlanPage on: finances.
	page stopListening.
	self assert: (Process allProcesses count: [ :each | each isTerminated not ]) equals: before
]

{ #category : 'tests' }
FSPlanPageTest >> testStopsListeningWhenAsked [

	| page |
	page := FSPlanPage on: finances.
	page stopListening.
	finances removePlannedPayment: finances plannedPayments first.
	self assert: page paymentRows size equals: 3
]

{ #category : 'tests' }
FSPlanPageTest >> testTypedValuesSurviveAnotherChange [

	self typePlanMonths: '3' goal: '60000' taxRate: '20'.
	self inWindow: [ self spend: 50 in: 'Food' on: (Date year: 2027 month: 1 day: 10) ].
	self assert: plan planTexts first equals: '3'
]

{ #category : 'helpers' }
FSPlanPageTest >> typePlanMonths: months goal: goal taxRate: taxRate [

	self inWindow: [
		plan
			typeEmergencyMonths: months
			goal: goal
			taxRate: taxRate
			taxCategories: 'Impuestos, IVA'
			adaptationMonths: '2026-10, 11/2026'
			projectionDates: '30/06/2027' ]
]
