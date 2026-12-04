"
I am the Charts page: four cards, living expenses and savings per month, the net worth then projected, and the living expenses by category. Each card holds one small chart per currency that holds or moves money, each with its own scale: nothing is converted, since the boliviano floats.
"
Class {
	#name : 'FSChartsPage',
	#superclass : 'FSPage',
	#instVars : [
		'charts',
		'chartData',
		'stacks',
		'currencies'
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
FSChartsPage >> chartAt: anIndex in: aCurrency [

	^ (charts at: aCurrency) at: anIndex
]

{ #category : 'updating' }
FSChartsPage >> chartTitles [
	"Card by card, one title per currency"

	^ (1 to: 4) flatCollect: [ :index | currencies collect: [ :each | self titleOfChart: index in: each ] ]
]

{ #category : 'initialization' }
FSChartsPage >> initializeParts [

	chartData := FSChartData on: finances.
	currencies := #(  ).
	charts := Dictionary new.
	stacks := (1 to: 4) collect: [ :each |
		          ToElement new
			          layout: (BlLinearLayout vertical interspace: 8);
			          constraintsDo: [ :c |
				          c horizontal matchParent.
				          c vertical matchParent ];
			          yourself ].
	self addChildren: {
		(self fillingRowOf: {
			 (self fillingCardOf: (stacks at: 1) weight: 1).
			 (self fillingCardOf: (stacks at: 2) weight: 1) }).
		(self fillingRowOf: {
			 (self fillingCardOf: (stacks at: 3) weight: 2).
			 (self fillingCardOf: (stacks at: 4) weight: 1) }) }
]

{ #category : 'initialization' }
FSChartsPage >> newChartsFor: aCurrency [
	"One chart per card, in the order of the cards"

	| result |
	result := (1 to: 4) collect: [ :each |
		          FSBarChartElement new
			          constraintsDo: [ :c | c vertical matchParent ];
			          yourself ].
	(result at: 1) colors: [ :bar | self expenseColor ].
	(result at: 2) colors: [ :bar |
		bar value < 0
			ifTrue: [ self lossColor ]
			ifFalse: [ self savingColor ] ].
	(result at: 4)
		beHorizontal;
		colors: [ :bar | self expenseColor ].
	^ result
]

{ #category : 'updating' }
FSChartsPage >> refresh [

	self showChartsOf: chartData currencies.
	currencies do: [ :each | self refreshChartsIn: each ]
]

{ #category : 'updating' }
FSChartsPage >> refreshChartsIn: aCurrency [

	| projected total categories |
	(self chartAt: 1 in: aCurrency)
		title: (self titleOfChart: 1 in: aCurrency);
		bars: (chartData livingExpensesBarsIn: aCurrency).
	(self chartAt: 2 in: aCurrency)
		title: (self titleOfChart: 2 in: aCurrency);
		bars: (chartData savingsBarsIn: aCurrency).
	projected := chartData projectionsToCome collect: [ :each | (self dayNameOf: each date) -> (each netWorth at: aCurrency) amount ].
	(self chartAt: 3 in: aCurrency)
		title: (self titleOfChart: 3 in: aCurrency);
		colors: [ :bar |
			(projected includes: bar)
				ifTrue: [ self projectionColor ]
				ifFalse: [ self savingColor ] ];
		bars: (chartData netWorthBarsIn: aCurrency) , projected.
	categories := chartData categoryBarsIn: aCurrency.
	total := categories inject: 0 into: [ :sum :each | sum + each value ].
	(self chartAt: 4 in: aCurrency)
		title: (self titleOfChart: 4 in: aCurrency);
		tips: [ :bar |
			bar key , ' · ' , (FSMoney amount: bar value currency: aCurrency) wholeString , ' · '
			, (bar value * 100 / total) rounded printString , ' % of living expenses' ];
		bars: categories
]

{ #category : 'updating' }
FSChartsPage >> showChartsOf: someCurrencies [
	"Make the charts of the currencies that hold or move money now, if they changed"

	someCurrencies = currencies ifTrue: [ ^ self ].
	currencies := someCurrencies.
	charts := Dictionary new.
	currencies do: [ :each | charts at: each put: (self newChartsFor: each) ].
	stacks withIndexDo: [ :stack :index |
		stack
			removeChildren;
			addChildren: (currencies collect: [ :each | (charts at: each) at: index ]) ]
]

{ #category : 'updating' }
FSChartsPage >> titleOfChart: anIndex in: aCurrency [

	| suffix |
	suffix := ' (' , aCurrency code , ')'.
	anIndex = 1 ifTrue: [ ^ 'Living expenses per month' , suffix ].
	anIndex = 2 ifTrue: [ ^ 'Savings per month' , suffix ].
	anIndex = 4 ifTrue: [ ^ 'Living expenses by category' , suffix ].
	^ chartData missingProjectionText
		  ifEmpty: [ 'Net worth at the end of each month, then projected' , suffix ]
		  ifNotEmpty: [ :why | 'Net worth at the end of each month' , suffix , ': ' , why ]
]
