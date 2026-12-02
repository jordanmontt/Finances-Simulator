"
I am the Charts page: four bar charts on cards, living expenses and savings per month, the net worth then projected, and the living expenses by category.
"
Class {
	#name : 'FSChartsPage',
	#superclass : 'FSPage',
	#instVars : [
		'charts',
		'chartData'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'accessing' }
FSChartsPage class >> title [

	^ 'Charts'
]

{ #category : 'updating' }
FSChartsPage >> chartAt: anIndex [

	^ charts at: anIndex
]

{ #category : 'updating' }
FSChartsPage >> chartTitles [

	| netWorthTitle |
	netWorthTitle := chartData missingRateText
		                 ifEmpty: [ 'Net worth at the end of each month, then projected (BOB)' ]
		                 ifNotEmpty: [ :why | 'Net worth: ' , why ].
	^ {
		  'Living expenses per month (BOB)'.
		  'Savings per month (BOB)'.
		  netWorthTitle.
		  'Living expenses by category (BOB)' }
]

{ #category : 'initialization' }
FSChartsPage >> fillingCardOf: aChart weight: aNumber [
	"A chart card as high as its row, taking aNumber shares of its width"

	^ (self chartCardOf: aChart height: 0)
		  constraintsDo: [ :c |
			  c vertical matchParent.
			  c linear weight: aNumber ];
		  yourself
]

{ #category : 'initialization' }
FSChartsPage >> fillingRowOf: someCards [
	"A row that shares the height of the page with the other rows"

	^ (self rowOf: someCards)
		  constraintsDo: [ :c | c vertical matchParent ];
		  yourself
]

{ #category : 'initialization' }
FSChartsPage >> initializeParts [

	chartData := FSChartData on: finances.
	charts := (1 to: 4) collect: [ :each | FSBarChartElement new ].
	(charts at: 1) colors: [ :bar | self expenseColor ].
	(charts at: 2) colors: [ :bar |
		bar value < 0
			ifTrue: [ self lossColor ]
			ifFalse: [ self savingColor ] ].
	(charts at: 4)
		beHorizontal;
		colors: [ :bar | self expenseColor ].
	self addChildren: {
		(self fillingRowOf: {
			 (self fillingCardOf: (charts at: 1) weight: 1).
			 (self fillingCardOf: (charts at: 2) weight: 1) }).
		(self fillingRowOf: {
			 (self fillingCardOf: (charts at: 3) weight: 2).
			 (self fillingCardOf: (charts at: 4) weight: 1) }) }
]

{ #category : 'updating' }
FSChartsPage >> refresh [

	| projected total |
	charts with: self chartTitles do: [ :chart :title | chart title: title ].
	(charts at: 1) bars: chartData livingExpensesBars.
	(charts at: 2) bars: chartData savingsBars.
	projected := chartData projectionsToCome collect: [ :each | (self dayNameOf: each date) -> each netWorth amount ].
	(charts at: 3)
		colors: [ :bar |
			(projected includes: bar)
				ifTrue: [ self projectionColor ]
				ifFalse: [ self savingColor ] ];
		bars: chartData netWorthBars , projected.
	total := chartData categoryBars inject: 0 into: [ :sum :each | sum + each value ].
	(charts at: 4)
		tips: [ :bar |
			bar key , ' · ' , (FSMoney bob: bar value) wholeString , ' · ' , (bar value * 100 / total) rounded printString
			, ' % of living expenses' ];
		bars: chartData categoryBars
]
