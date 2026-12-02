"
I am the Charts page: living expenses and savings per month, the net worth at the end of each month and as projected, and the living expenses by category, drawn with Bloc Plotter.

I am the only presenter that knows Bloc Plotter. The data of each chart is computed apart from its drawing (`livingExpensesBars`, `savingsBars`, ...), so tests check what the charts show without opening a window.
"
Class {
	#name : 'FSChartsPresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'canvas',
		'figure',
		'tooltip',
		'tooltipLabel',
		'tooltipText'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'drawing' }
FSChartsPresenter >> amountTextOf: aNumber [
	"Tick labels in thousands keep the axes narrow: 12,500 is 12.5k"

	aNumber abs < 1000 ifTrue: [ ^ aNumber rounded printString ].
	^ (aNumber / 1000 printShowingDecimalPlaces: 1) , 'k'
]

{ #category : 'drawing' }
FSChartsPresenter >> bars: someBars colors: aColorBlock tips: aTipBlock on: aChart [

	| plot |
	someBars ifEmpty: [ ^ self ].
	plot := aChart barX: (someBars collect: [ :each | each key ]) height: (someBars collect: [ :each | each value asFloat ]).
	plot color: (someBars collect: aColorBlock).
	self hover: plot telling: [ :index | aTipBlock value: (someBars at: index) ].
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

	| bars total plot |
	someBars ifEmpty: [ ^ self ].
	bars := someBars reversed.
	total := someBars inject: 0 into: [ :sum :each | sum + each value ].
	plot := aChart barhY: (bars collect: [ :each | each key ]) width: (bars collect: [ :each | each value asFloat ]).
	plot color: self expenseColor.
	self hover: plot telling: [ :index |
		| bar |
		bar := bars at: index.
		bar key , ' · ' , (FSMoney bob: bar value) printString , ' · ' , (bar value * 100 / total) rounded printString
		, ' % of living expenses' ].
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

{ #category : 'drawing' }
FSChartsPresenter >> hideTooltipOver: aPatch [

	tooltipText := ''.
	aPatch opacity: 1.
	tooltip visibility: BlVisibility hidden
]

{ #category : 'drawing' }
FSChartsPresenter >> hover: aBarPlot telling: aBlock [
	"Show what aBlock answers for the bar under the mouse"

	aBarPlot
		whenPatch: BlMouseEnterEvent do: [ :event :bar | self showTooltip: (aBlock value: bar bin) over: bar ];
		whenPatch: BlMouseLeaveEvent do: [ :event :bar | self hideTooltipOver: bar ]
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

	| titles result netWorth projected |
	titles := self chartTitles.
	result := BpFigure new
		          rows: 2 columns: 2;
		          constraintsDo: [ :c |
			          c horizontal matchParent.
			          c vertical matchParent ];
		          yourself.
	self
		bars: self livingExpensesBars
		colors: [ :each | self expenseColor ]
		tips: [ :each | self tipOf: each ]
		on: (result chartAtRow: 1 column: 1).
	self
		bars: self savingsBars
		colors: [ :each |
			each value < 0
				ifTrue: [ self lossColor ]
				ifFalse: [ self savingColor ] ]
		tips: [ :each | self tipOf: each ]
		on: (result chartAtRow: 1 column: 2).
	netWorth := self netWorthBars.
	projected := self projectedNetWorthBars.
	self
		bars: netWorth , projected
		colors: [ :each |
			(projected includes: each)
				ifTrue: [ self projectionColor ]
				ifFalse: [ self savingColor ] ]
		tips: [ :each |
			(projected includes: each)
				ifTrue: [ each key , ', projected · ' , (FSMoney bob: each value) printString ]
				ifFalse: [ self tipOf: each ] ]
		on: (result chartAtRow: 2 column: 1).
	self categoryBars: self categoryBars on: (result chartAtRow: 2 column: 2).
	result charts with: titles do: [ :chart :title | chart title: title ].
	^ result
]

{ #category : 'drawing' }
FSChartsPresenter >> newTooltip [
	"A dark box with the value of the bar under the mouse; it never takes the mouse itself"

	tooltipLabel := BlTextElement new.
	tooltip := BlElement new
		           layout: BlLinearLayout horizontal;
		           constraintsDo: [ :c |
			           c horizontal fitContent.
			           c vertical fitContent ];
		           padding: (BlInsets
			            top: 6
			            left: 10
			            bottom: 6
			            right: 10);
		           geometry: (BlRoundedRectangleGeometry cornerRadius: 6);
		           background: (Color fromHexString: '1F2933');
		           visibility: BlVisibility hidden;
		           addChild: tooltipLabel;
		           yourself.
	tooltip preventMeAndChildrenMouseEvents.
	^ tooltip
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
	tooltipText := ''.
	canvas blocElement: (BlElement new
		 constraintsDo: [ :c |
			 c horizontal matchParent.
			 c vertical matchParent ];
		 addChild: figure;
		 addChild: self newTooltip;
		 yourself)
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

{ #category : 'drawing' }
FSChartsPresenter >> showTooltip: aString over: aPatch [

	| anchor |
	tooltipText := aString.
	tooltipLabel text: (aString asRopedText
		 fontSize: 12;
		 foreground: Color white;
		 yourself).
	aPatch opacity: 0.75.
	anchor := tooltip parent globalPointToLocal: aPatch boundsInSpace asRectangle topCenter.
	tooltip
		position: (anchor x - 60 max: 0) @ (anchor y - 34 max: 0);
		visibility: BlVisibility visible
]

{ #category : 'drawing' }
FSChartsPresenter >> tipOf: aBar [

	^ aBar key , ' · ' , (FSMoney bob: aBar value) printString
]

{ #category : 'accessing' }
FSChartsPresenter >> tooltipText [
	"What the tooltip says, empty when it is hidden"

	^ tooltipText
]
