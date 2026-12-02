"
I test the Movements page.
"
Class {
	#name : 'FSMovementsPresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'movements'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSMovementsPresenterTest >> setUp [

	super setUp.
	movements := self presenterOn: FSMovementsPresenter
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testAllMovementsNewestFirst [

	self assert: movements rows size equals: 8.
	self assert: movements rows first date equals: (Date year: 2027 month: 1 day: 5).
	self assert: movements rows last date equals: (Date year: 2026 month: 10 day: 1)
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testCellsShowTheMovement [

	movements selectTypeNamed: 'Incomes'.
	self assert: (movements cellsOf: movements rows first) equals: #( '2026-11-30' 'Income' 'BISA' 'Salary' '' '' '138,084.00 BOB' )
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFilterByCategory [

	self assert: movements categoryFilterNames equals: #( 'All categories' 'Food' 'Rent' 'Salary' ).
	movements selectCategoryNamed: 'Food'.
	self assert: movements rows size equals: 4
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFilterByMonth [

	self
		assert: movements monthFilterNames
		equals: #( 'All months' 'January 2027' 'December 2026' 'November 2026' 'October 2026 (adaptation)' ).
	movements selectMonthNamed: 'November 2026'.
	self assert: movements rows size equals: 3
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFilterByType [

	movements selectTypeNamed: 'Expenses'.
	self assert: movements rows size equals: 7.
	movements selectTypeNamed: 'Incomes'.
	self assert: movements rows size equals: 1
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFiltersCombine [

	movements selectMonthNamed: 'November 2026'.
	movements selectCategoryNamed: 'Food'.
	self assert: movements rows size equals: 1
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFiltersSurviveAChange [

	movements selectMonthNamed: 'November 2026'.
	self spend: 50 in: 'Food' on: (Date year: 2026 month: 11 day: 20).
	self assert: movements rows size equals: 4
]

{ #category : 'tests' }
FSMovementsPresenterTest >> testFooterAddsUpTheShownMovements [

	self assert: movements footerText equals: '8 movements · income 138,084.00 BOB · expenses 11,600.00 BOB'.
	movements selectMonthNamed: 'January 2027'.
	self assert: movements footerText equals: '1 movement · income 0.00 BOB · expenses 200.00 BOB'
]
