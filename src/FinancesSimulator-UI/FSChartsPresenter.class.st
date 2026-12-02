"
I am the Charts page: living expenses and savings per month, the net worth at the end of each month and as projected, and the living expenses by category, drawn with Bloc Plotter.

I am the only presenter that knows Bloc Plotter. The data of each chart is computed apart from its drawing (`livingExpensesBars`, `savingsBars`, ...), so tests check what the charts show without opening a window.
"
Class {
	#name : 'FSChartsPresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'canvas',
		'figure'
	],
	#category : 'FinancesSimulator-UI',
	#package : 'FinancesSimulator-UI'
}

{ #category : 'drawing' }
FSChartsPresenter >> amountTextOf: aNumber [
	"Tick labels in thousands keep the axes narrow: 12,500 is 12.5k"

	aNumber abs < 1000 ifTrue: [ ^ aNumber rounded printString ].
	^ (aNumber / 1000 printShowingDecimalPlaces: 1) , 'k'
]

{ #category : 'drawing' }
FSChartsPresenter >> bars: someBars colors: aBlock on: aChart [

	someBars ifEmpty: [ ^ self ].
	(aChart barX: (someBars collect: [ :each | each key ]) height: (someBars collect: [ :each | each value asFloat ])) color:
		(someBars collect: aBlock).
	aChart
		yTickFormatter: [ :value | self amountTextOf: value ];
		grid: true
]

{ #category : 'private' }
FSChartsPresenter >> barsOf: aBlock [
	"The chart's title says why when a rate is missing; the chart then stays empty"

	^ aBlock
		  on: FSMissingRate
		  do: [ #(  ) ]
]

{ #category : 'chart data' }
FSChartsPresenter >> categoryBars [
	"Category -> living expenses in bolivianos since the first movement, the largest first"

	^ self barsOf: [ finances livingExpensesByCategory collect: [ :each | each key -> each value amount ] ]
]

{ #category : 'drawing' }
FSChartsPresenter >> categoryBars: someBars on: aChart [
	"Horizontal bars, the largest on top"

	| bars |
	someBars ifEmpty: [ ^ self ].
	bars := someBars reversed.
	(aChart barhY: (bars collect: [ :each | each key ]) width: (bars collect: [ :each | each value asFloat ])) color:
		self expenseColor.
	aChart
		xTickFormatter: [ :value | self amountTextOf: value ];
		grid: true
]

{ #category : 'chart data' }
FSChartsPresenter >> chartTitles [

	^ {
		  'Living expenses per month (BOB)'.
		  'Savings per month (BOB)'.
		  self netWorthTitle.
		  'Living expenses by category (BOB)' }
]

{ #category : 'layout' }
FSChartsPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 12;
		  add: canvas;
		  yourself
]

{ #category : 'drawing' }
FSChartsPresenter >> expenseColor [

	^ Color fromHexString: 'D9822B'
]

{ #category : 'accessing' }
FSChartsPresenter >> figure [

	^ figure
]

{ #category : 'initialization' }
FSChartsPresenter >> initializePresenters [

	canvas := self instantiate: SpBlocPresenter
]

{ #category : 'chart data' }
FSChartsPresenter >> livingExpensesBars [
	"Month name -> living expenses in bolivianos, for every month"

	^ self barsOf: [
		  finances months collect: [ :each | (self shortNameOf: each asDate) -> (finances livingExpensesIn: each) amount ] ]
]

{ #category : 'drawing' }
FSChartsPresenter >> lossColor [

	^ Color fromHexString: 'C0392B'
]

{ #category : 'chart data' }
FSChartsPresenter >> netWorthBars [
	"Month name -> net worth in bolivianos at the end of the month, or today for this month"

	^ self barsOf: [
		  finances months collect: [ :each |
			  (self shortNameOf: each asDate) -> (finances netWorthIn: FSCurrency bob on: (each end asDate min: finances today)) amount ] ]
]

{ #category : 'chart data' }
FSChartsPresenter >> netWorthTitle [

	^ [
		  finances netWorthIn: FSCurrency bob.
		  'Net worth at the end of each month, then projected (BOB)' ]
		  on: FSMissingRate
		  do: [ :error | 'Net worth: ' , error messageText , ' yet: add it in Settings' ]
]

{ #category : 'drawing' }
FSChartsPresenter >> newFigure [

	| titles result savings netWorth projected |
	titles := self chartTitles.
	result := BpFigure new
		          rows: 2 columns: 2;
		          constraintsDo: [ :c |
			          c horizontal matchParent.
			          c vertical matchParent ];
		          yourself.
	self bars: self livingExpensesBars colors: [ :each | self expenseColor ] on: (result chartAtRow: 1 column: 1).
	savings := self savingsBars.
	self
		bars: savings
		colors: [ :each |
			each value < 0
				ifTrue: [ self lossColor ]
				ifFalse: [ self savingColor ] ]
		on: (result chartAtRow: 1 column: 2).
	netWorth := self netWorthBars.
	projected := self projectedNetWorthBars.
	self
		bars: netWorth , projected
		colors: [ :each |
			(projected includes: each)
				ifTrue: [ self projectionColor ]
				ifFalse: [ self savingColor ] ]
		on: (result chartAtRow: 2 column: 1).
	self categoryBars: self categoryBars on: (result chartAtRow: 2 column: 2).
	result charts with: titles do: [ :chart :title | chart title: title ].
	^ result
]

{ #category : 'chart data' }
FSChartsPresenter >> projectedNetWorthBars [
	"Date -> projected net worth in bolivianos, for the projection dates still to come"

	^ self barsOf: [
		  (finances projections select: [ :each | each date > finances today ]) collect: [ :each |
			  (self shortNameOf: each date) -> each netWorth amount ] ]
]

{ #category : 'drawing' }
FSChartsPresenter >> projectionColor [

	^ Color fromHexString: '9AB8C8'
]

{ #category : 'updating' }
FSChartsPresenter >> refresh [

	figure := self newFigure.
	canvas blocElement: figure
]

{ #category : 'drawing' }
FSChartsPresenter >> savingColor [

	^ Color fromHexString: '2E7D9A'
]

{ #category : 'chart data' }
FSChartsPresenter >> savingsBars [
	"Month name -> savings in bolivianos, for every month"

	^ self barsOf: [ finances months collect: [ :each | (self shortNameOf: each asDate) -> (finances savingsIn: each) amount ] ]
]

{ #category : 'private' }
FSChartsPresenter >> shortNameOf: aDate [

	^ (aDate monthName first: 3) , ' ' , aDate year printString
]
