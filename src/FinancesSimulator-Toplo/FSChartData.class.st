"
I answer what the charts draw, from the user's finances: bars as label -> amount in bolivianos, in the order to draw them.

A bar that needs an exchange rate not entered yet is left out: the chart is then empty, and its title says which rate to add (see #missingRateText).
"
Class {
	#name : 'FSChartData',
	#superclass : 'Object',
	#instVars : [
		'finances'
	],
	#category : 'FinancesSimulator-Toplo-Support',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Support'
}

{ #category : 'instance creation' }
FSChartData class >> on: aFinances [

	^ self new setFinances: aFinances
]

{ #category : 'chart data' }
FSChartData >> barsOf: aBlock [

	^ aBlock
		  on: FSMissingRate
		  do: [ #(  ) ]
]

{ #category : 'chart data' }
FSChartData >> categoryBars [
	"Category -> living expenses since the first movement, the largest first"

	^ self barsOf: [ finances livingExpensesByCategory collect: [ :each | each key -> each value amount ] ]
]

{ #category : 'chart data' }
FSChartData >> livingExpensesBars [
	"Month -> living expenses, for every month"

	^ self barsOf: [ finances months collect: [ :each | (self shortNameOf: each start) -> (finances livingExpensesIn: each) amount ] ]
]

{ #category : 'chart data' }
FSChartData >> missingRateText [
	"Why the net worth cannot be drawn, or nothing when it can"

	^ [
		  finances netWorthIn: FSCurrency bob.
		  '' ]
		  on: FSMissingRate
		  do: [ :error | error messageText , ' yet: add it in Settings' ]
]

{ #category : 'chart data' }
FSChartData >> netWorthBars [
	"Month -> net worth at the end of the month, or today for this month"

	^ self barsOf: [
		  finances months collect: [ :each |
			  (self shortNameOf: each start) -> (finances netWorthIn: FSCurrency bob on: (each end asDate min: finances today)) amount ] ]
]

{ #category : 'chart data' }
FSChartData >> projectionsToCome [
	"The projections of the dates still to come, the earliest first"

	^ self barsOf: [ (finances projections select: [ :each | each date > finances today ]) asArray ]
]

{ #category : 'chart data' }
FSChartData >> savingsBars [
	"Month -> savings, for every month; a loss is negative"

	^ self barsOf: [ finances months collect: [ :each | (self shortNameOf: each start) -> (finances savingsIn: each) amount ] ]
]

{ #category : 'chart data' }
FSChartData >> setFinances: aFinances [

	finances := aFinances
]

{ #category : 'chart data' }
FSChartData >> shortNameOf: aDate [
	"Like Oct 2026"

	^ (aDate monthName first: 3) , ' ' , aDate year printString
]
