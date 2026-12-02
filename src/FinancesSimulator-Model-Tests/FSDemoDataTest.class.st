"
I check that the demo data gives every page of the app something to show, whatever day it is.
"
Class {
	#name : 'FSDemoDataTest',
	#superclass : 'TestCase',
	#instVars : [
		'finances'
	],
	#category : 'FinancesSimulator-Model-Tests-Demo',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Demo'
}

{ #category : 'running' }
FSDemoDataTest >> setUp [

	super setUp.
	finances := FSFinances withClock: (FSFixedClock on: (Date year: 2026 month: 12 day: 2)).
	FSDemoData fill: finances
]

{ #category : 'tests' }
FSDemoDataTest >> testEveryInvoiceMatchesItsIncome [

	self assert: finances conversions size equals: 3.
	finances conversions do: [ :conversion |
		self assert: conversion isConsistent.
		self assert: (finances movements anySatisfy: [ :each |
			 (each isKindOf: FSIncome) and: [ each date = conversion date and: [ each amount = conversion total ] ] ]) ]
]

{ #category : 'tests' }
FSDemoDataTest >> testEveryNumberCanBeComputed [

	self
		shouldnt: [
			finances netWorthIn: FSCurrency usd.
			finances projections.
			finances apartmentGoal progress.
			finances emergencyFund progress ]
		raise: FSMissingRate.
	self assert: finances averagedMonths isNotEmpty
]

{ #category : 'tests' }
FSDemoDataTest >> testExpensesVaryLikeRealOnes [

	| food |
	food := (finances movements select: [ :each | (each isKindOf: FSExpense) and: [ each category = 'Food' ] ]) collect: [ :each |
		        each amount amount ].
	self assert: food asSet size > (food size / 2).
	self assert: (food allSatisfy: [ :each | each between: 80 and: 450 ])
]

{ #category : 'tests' }
FSDemoDataTest >> testFoodHasNotesAndSubcategories [

	| food |
	food := finances movements select: [ :each | each isExpense and: [ each category = 'Food' ] ].
	self assert: (food allSatisfy: [ :each | each subcategory = 'Groceries' and: [ each note isNotEmpty ] ])
]

{ #category : 'tests' }
FSDemoDataTest >> testInvoicedPaymentsPayTaxes [

	self assert: (finances movements count: [ :each | finances isTax: each ]) equals: 2.
	self assert: (finances movements anySatisfy: [ :each | each isKindOf: FSTransfer ])
]

{ #category : 'tests' }
FSDemoDataTest >> testSixMonthsUpToToday [

	self assert: finances months size equals: 6.
	self assert: finances months first equals: (Month year: 2026 month: 7).
	self assert: (finances movements allSatisfy: [ :each | each date <= finances today ])
]

{ #category : 'tests' }
FSDemoDataTest >> testSpendsEveryDayUpToToday [

	| day |
	day := Date year: 2026 month: 7 day: 1.
	[ day <= finances today ] whileTrue: [
		self
			assert: (finances movements anySatisfy: [ :each | (each isKindOf: FSExpense) and: [ each date = day ] ])
			description: day yyyymmdd.
		day := day addDays: 1 ]
]

{ #category : 'tests' }
FSDemoDataTest >> testThePlanLooksAhead [

	self assert: finances plannedPayments size equals: 3.
	self assert: (finances plannedPayments allSatisfy: [ :each | each date > finances today ]).
	self assert: (finances settings projectionDates allSatisfy: [ :each | each > finances today ]).
	self assert: finances settings adaptationMonths equals: { (Month year: 2026 month: 7) }
]

{ #category : 'tests' }
FSDemoDataTest >> testTheSameDataEveryTime [

	| again |
	again := FSFinances withClock: (FSFixedClock on: (Date year: 2026 month: 12 day: 2)).
	FSDemoData fill: again.
	self assert: again movements size equals: finances movements size.
	self assert: (again livingExpensesIn: again today month) equals: (finances livingExpensesIn: finances today month)
]
