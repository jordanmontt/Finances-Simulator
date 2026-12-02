"
I test the Plan page.
"
Class {
	#name : 'FSPlanPresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'plan'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSPlanPresenterTest >> setUp [

	super setUp.
	plan := self presenterOn: FSPlanPresenter
]

{ #category : 'tests' }
FSPlanPresenterTest >> testAddAPayment [

	plan typePaymentDate: '15/03/2027' amount: '9000' invoiced: false.
	plan pressAddPayment.
	self assert: finances plannedPayments size equals: 4.
	self assert: (plan cellsOf: plan paymentRows second) equals: #( '15 Mar 2027' '9,000.00 EUR' 'No' ).
	self assert: plan messageText equals: ''
]

{ #category : 'tests' }
FSPlanPresenterTest >> testEveryPlanValueIsExplained [

	self assert: plan planHints size equals: 6.
	self
		assert: plan planHints last
		equals: 'The dates the Summary projects your net worth to, such as the end of the year and of the contract'
]

{ #category : 'tests' }
FSPlanPresenterTest >> testInvalidPaymentShowsWhy [

	plan typePaymentDate: 'next month' amount: '9000' invoiced: true.
	plan pressAddPayment.
	self assert: plan messageText equals: '"next month" is not a date like 2026-11-30 or 30/11/2026'.
	self assert: finances plannedPayments size equals: 3
]

{ #category : 'tests' }
FSPlanPresenterTest >> testInvalidPlanValueShowsWhyAndChangesNothing [

	self typePlanMonths: '2,5' goal: '60000' taxRate: '20'.
	plan pressSave.
	self assert: plan messageText equals: '"2,5" is not a whole number'.
	self assert: plan messageIsError.
	self assert: finances settings emergencyFundMonths equals: 6.
	self assert: finances settings apartmentGoal equals: (FSMoney usd: 80000)
]

{ #category : 'tests' }
FSPlanPresenterTest >> testMainActionsStandOut [

	self assert: plan mainActions equals: #( 'Add payment' 'Save plan' )
]

{ #category : 'tests' }
FSPlanPresenterTest >> testPlanNeedsAProjectionDate [

	plan
		typeEmergencyMonths: '6'
		goal: '80000'
		taxRate: '25'
		taxCategories: 'impuestos'
		adaptationMonths: ''
		projectionDates: ' , '.
	plan pressSave.
	self assert: plan messageText equals: 'Give at least one projection date'.
	self assert: finances settings projectionDates size equals: 2
]

{ #category : 'tests' }
FSPlanPresenterTest >> testRemoveTheSelectedPayment [

	self deny: plan canRemovePayment.
	plan selectPaymentAt: 1.
	self assert: plan canRemovePayment.
	plan pressRemovePayment.
	self assert: finances plannedPayments size equals: 2.
	self assert: plan paymentRows first date equals: (Date year: 2027 month: 6 day: 30)
]

{ #category : 'tests' }
FSPlanPresenterTest >> testSaveThePlan [

	| settings |
	self typePlanMonths: '3' goal: '60000' taxRate: '20'.
	plan pressSave.
	settings := finances settings.
	self assert: settings emergencyFundMonths equals: 3.
	self assert: settings apartmentGoal equals: (FSMoney usd: 60000).
	self assert: settings maximumTaxRate equals: 1 / 5.
	self assert: settings taxCategories equals: #( 'impuestos' 'iva' ).
	self assert: settings adaptationMonths equals: {
		(Month year: 2026 month: 10).
		(Month year: 2026 month: 11) }.
	self assert: settings projectionDates equals: { (Date year: 2027 month: 6 day: 30) }.
	self assert: plan messageText equals: 'Plan saved: the Summary and the charts use it now.'.
	self deny: plan messageIsError
]

{ #category : 'tests' }
FSPlanPresenterTest >> testShowsThePlanValues [

	self assert: plan planTexts equals: #( '6' '80000.00' '25.00' 'impuesto, impuestos' '2026-10' '2026-12-31, 2027-10-31' )
]

{ #category : 'tests' }
FSPlanPresenterTest >> testShowsThePlannedPayments [

	self assert: plan paymentRows size equals: 3.
	self assert: (plan cellsOf: plan paymentRows first) equals: #( '28 Feb 2027' '9,500.00 EUR' 'Yes' )
]

{ #category : 'tests' }
FSPlanPresenterTest >> testTypedValuesSurviveAnotherChange [

	self typePlanMonths: '3' goal: '60000' taxRate: '20'.
	self spend: 50 in: 'Food' on: (Date year: 2027 month: 1 day: 10).
	self assert: plan planTexts first equals: '3'
]

{ #category : 'helpers' }
FSPlanPresenterTest >> typePlanMonths: months goal: goal taxRate: taxRate [

	plan
		typeEmergencyMonths: months
		goal: goal
		taxRate: taxRate
		taxCategories: 'Impuestos, IVA'
		adaptationMonths: '2026-10, 11/2026'
		projectionDates: '30/06/2027'
]
