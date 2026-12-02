"
I test what the charts draw.
"
Class {
	#name : 'FSChartDataTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'data'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'tests' }
FSChartDataTest >> setUp [

	super setUp.
	data := FSChartData on: finances
]

{ #category : 'tests' }
FSChartDataTest >> testAMissingRateEmptiesTheNetWorthAndSaysWhy [

	data := FSChartData on: self dollarsOnly.
	self assert: data netWorthBars isEmpty.
	self assert: data projectionsToCome isEmpty.
	self assert: data missingRateText equals: 'No exchange rate converts USD to BOB yet: add it in Settings'
]

{ #category : 'tests' }
FSChartDataTest >> testFollowsTheFinances [

	self spend: 300 in: 'Transport' on: (Date year: 2027 month: 1 day: 10).
	self assert: data livingExpensesBars last equals: 'Jan 2027' -> 500.
	self assert: data categoryBars last equals: 'Transport' -> 300
]

{ #category : 'tests' }
FSChartDataTest >> testLivingExpensesByCategory [

	self assert: data categoryBars equals: {
		('Rent' -> 6500).
		('Food' -> 5100) }
]

{ #category : 'tests' }
FSChartDataTest >> testLivingExpensesPerMonth [

	self assert: data livingExpensesBars equals: {
		('Oct 2026' -> 3500).
		('Nov 2026' -> 3500).
		('Dec 2026' -> 4400).
		('Jan 2027' -> 200) }
]

{ #category : 'tests' }
FSChartDataTest >> testNetWorthAtTheEndOfEachMonth [

	self assert: (data netWorthBars collect: [ :each | each key ]) equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' ).
	self assert: data netWorthBars first value equals: -1500 + (1500 * 13.01027s5).
	self assert: data netWorthBars last value equals: (finances netWorthIn: FSCurrency bob) amount
]

{ #category : 'tests' }
FSChartDataTest >> testProjectionsStillToCome [
	"31 December 2026 is past on 15 January 2027"

	self assert: (data projectionsToCome collect: [ :each | each date ]) equals: { (Date year: 2027 month: 10 day: 31) }.
	self assert: data missingRateText equals: ''
]

{ #category : 'tests' }
FSChartDataTest >> testSavingsPerMonth [

	self assert: data savingsBars equals: {
		('Oct 2026' -> -3500).
		('Nov 2026' -> 134584).
		('Dec 2026' -> -4400).
		('Jan 2027' -> -200) }
]
