"
I answer what the charts draw, from the user's finances: bars as label -> amount in one currency, in the order to draw them. There is one chart per currency (#currencies), each with its own scale, and nothing is converted.

The projections need the rate the bank paid for the euros still to come: without a bank invoice they are left out, and #missingProjectionText says why.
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
FSChartData >> categoryBarsIn: aCurrency [
	"Category -> living expenses since the first movement, the largest first"

	^ (finances livingExpensesByCategoryIn: aCurrency) collect: [ :each | each key -> each value amount ]
]

{ #category : 'chart data' }
FSChartData >> currencies [

	^ finances currencies
]

{ #category : 'chart data' }
FSChartData >> livingExpensesBarsIn: aCurrency [

	^ self monthBarsOf: [ :month | finances livingExpensesIn: month ] in: aCurrency
]

{ #category : 'chart data' }
FSChartData >> missingProjectionText [
	"Why the projections cannot be drawn, or nothing when they can"

	^ [
		  finances projections.
		  '' ]
		  on: FSMissingRate
		  do: [ :error | error messageText , ' yet: add a bank invoice on the Exchange page' ]
]

{ #category : 'chart data' }
FSChartData >> monthBarsOf: aBlock in: aCurrency [
	"Month -> what aBlock answers for it in aCurrency, for every month"

	^ finances months collect: [ :each | (self shortNameOf: each start) -> ((aBlock value: each) at: aCurrency) amount ]
]

{ #category : 'chart data' }
FSChartData >> netWorthBarsIn: aCurrency [
	"At the end of each month, or today for this month"

	^ self monthBarsOf: [ :month | finances netWorthOn: (month end asDate min: finances today) ] in: aCurrency
]

{ #category : 'chart data' }
FSChartData >> projectionsToCome [
	"The projections of the dates still to come, the earliest first"

	^ self barsOf: [ (finances projections select: [ :each | each date > finances today ]) asArray ]
]

{ #category : 'chart data' }
FSChartData >> savingsBarsIn: aCurrency [
	"A loss is negative"

	^ self monthBarsOf: [ :month | finances savingsIn: month ] in: aCurrency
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
