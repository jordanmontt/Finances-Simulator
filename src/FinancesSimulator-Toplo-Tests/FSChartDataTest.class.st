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
FSChartDataTest >> testAMissingInvoiceEmptiesTheProjectionsAndSaysWhy [

	| dollars |
	dollars := self dollarsOnly.
	dollars addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 2 day: 28) amount: (FSMoney eur: 9500) invoiced: true).
	data := FSChartData on: dollars.
	self assert: data projectionsToCome isEmpty.
	self assert: (data netWorthBarsIn: FSCurrency usd) size equals: 1.
	self
		assert: data missingProjectionText
		equals: 'No exchange rate converts EUR to BOB yet: add a bank invoice on the Exchange page'
]

{ #category : 'tests' }
FSChartDataTest >> testFollowsTheFinances [

	self spend: 300 in: 'Transport' on: (Date year: 2027 month: 1 day: 10).
	self assert: (data livingExpensesBarsIn: FSCurrency bob) last equals: 'Jan 2027' -> 500.
	self assert: (data categoryBarsIn: FSCurrency bob) last equals: 'Transport' -> 300
]

{ #category : 'tests' }
FSChartDataTest >> testLivingExpensesByCategory [

	self assert: (data categoryBarsIn: FSCurrency bob) equals: {
		('Rent' -> 6500).
		('Food' -> 5100) }.
	self assert: (data categoryBarsIn: FSCurrency eur) isEmpty
]

{ #category : 'tests' }
FSChartDataTest >> testLivingExpensesPerMonth [

	self assert: (data livingExpensesBarsIn: FSCurrency bob) equals: {
		('Oct 2026' -> 3500).
		('Nov 2026' -> 3500).
		('Dec 2026' -> 4400).
		('Jan 2027' -> 200) }
]

{ #category : 'tests' }
FSChartDataTest >> testNetWorthAtTheEndOfEachMonth [

	self
		assert: ((data netWorthBarsIn: FSCurrency bob) collect: [ :each | each key ])
		equals: #( 'Oct 2026' 'Nov 2026' 'Dec 2026' 'Jan 2027' ).
	self assert: (data netWorthBarsIn: FSCurrency bob) first value equals: -1500.
	self assert: (data netWorthBarsIn: FSCurrency bob) last value equals: (finances netWorth at: FSCurrency bob) amount.
	self assert: ((data netWorthBarsIn: FSCurrency eur) collect: [ :each | each value ]) equals: #( 1500 1500 1500 1500 )
]

{ #category : 'tests' }
FSChartDataTest >> testOneChartPerCurrencyWithMoney [

	self assert: data currencies equals: {
		FSCurrency bob.
		FSCurrency eur }.
	self assert: (FSChartData on: self dollarsOnly) currencies equals: { FSCurrency usd }
]

{ #category : 'tests' }
FSChartDataTest >> testProjectionsStillToCome [
	"31 December 2026 is past on 15 January 2027"

	self assert: (data projectionsToCome collect: [ :each | each date ]) equals: { (Date year: 2027 month: 10 day: 31) }.
	self assert: data missingProjectionText equals: ''
]

{ #category : 'tests' }
FSChartDataTest >> testSavingsPerMonth [

	self assert: (data savingsBarsIn: FSCurrency bob) equals: {
		('Oct 2026' -> -3500).
		('Nov 2026' -> 134584).
		('Dec 2026' -> -4400).
		('Jan 2027' -> -200) }.
	self assert: ((data savingsBarsIn: FSCurrency eur) collect: [ :each | each value ]) equals: #( 0 0 0 0 )
]
