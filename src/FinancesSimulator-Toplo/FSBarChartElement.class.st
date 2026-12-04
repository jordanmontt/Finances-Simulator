"
I am a bar chart drawn with Bloc Plotter: a title, bars given as label -> amount, and a tooltip saying what the bar under the mouse is worth.

The colour of each bar and what its tooltip says are blocks of the bar; by default, one colour and the amount in bolivianos. Horizontal bars keep the first one on top.
"
Class {
	#name : 'FSBarChartElement',
	#superclass : 'ToElement',
	#instVars : [
		'title',
		'bars',
		'isHorizontal',
		'colorBlock',
		'tipBlock',
		'chart',
		'tooltip',
		'tooltipLabel',
		'tooltipText',
		'clickBlock'
	],
	#category : 'FinancesSimulator-Toplo-Widgets',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Widgets'
}

{ #category : 'colors' }
FSBarChartElement class >> barColor [

	^ Color fromHexString: '2E7D9A'
]

{ #category : 'colors' }
FSBarChartElement class >> tooltipColor [

	^ Color fromHexString: '1F2933'
]

{ #category : 'drawing' }
FSBarChartElement >> amountTextOf: aNumber [
	"Tick labels in thousands keep the axes narrow: 12,500 is 12.5k"

	aNumber abs < 1000 ifTrue: [ ^ aNumber rounded printString ].
	^ (aNumber / 1000 printShowingDecimalPlaces: 1) , 'k'
]

{ #category : 'accessing' }
FSBarChartElement >> barColors [

	^ bars collect: colorBlock
]

{ #category : 'accessing' }
FSBarChartElement >> barLabels [

	^ bars collect: [ :each | each key ]
]

{ #category : 'api' }
FSBarChartElement >> bars: someBars [
	"Draw someBars, label -> amount, in this order"

	bars := someBars asArray.
	self draw
]

{ #category : 'api' }
FSBarChartElement >> beHorizontal [

	isHorizontal := true
]

{ #category : 'simulating' }
FSBarChartElement >> clickBarAt: anIndex [

	(self patchAt: anIndex) dispatchEvent: BlPrimaryClickEvent new
]

{ #category : 'api' }
FSBarChartElement >> colors: aBlock [
	"aBlock answers the colour of a bar, label -> amount"

	colorBlock := aBlock
]

{ #category : 'drawing' }
FSBarChartElement >> draw [

	| figure |
	figure := BpFigure new
		          rows: 1 columns: 1;
		          background: Color transparent;
		          constraintsDo: [ :c |
			          c horizontal matchParent.
			          c vertical matchParent ];
		          yourself.
	chart := figure chartAtRow: 1 column: 1.
	chart title: title.
	self plotOn: chart.
	tooltipText := ''.
	self
		removeChildren;
		addChild: figure;
		addChild: self newTooltip
]

{ #category : 'drawing' }
FSBarChartElement >> drawnBars [
	"Bloc Plotter draws horizontal bars from the bottom up"

	isHorizontal ifTrue: [ ^ bars reversed ].
	^ bars
]

{ #category : 'drawing' }
FSBarChartElement >> hideTooltipOver: aPatch [

	tooltipText := ''.
	aPatch opacity: 1.
	tooltip visibility: BlVisibility hidden
]

{ #category : 'simulating' }
FSBarChartElement >> hoverBarAt: anIndex [

	(self patchAt: anIndex) dispatchEvent: BlMouseEnterEvent new
]

{ #category : 'initialization' }
FSBarChartElement >> initialize [

	super initialize.
	self
		layout: BlFrameLayout new;
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
	title := ''.
	bars := #(  ).
	isHorizontal := false.
	colorBlock := [ :bar | self class barColor ].
	tipBlock := [ :bar | bar key , ' · ' , (FSMoney bob: bar value) wholeString ].
	clickBlock := [ :bar |  ].
	self draw
]

{ #category : 'simulating' }
FSBarChartElement >> leaveBarAt: anIndex [

	(self patchAt: anIndex) dispatchEvent: BlMouseLeaveEvent new
]

{ #category : 'drawing' }
FSBarChartElement >> newTooltip [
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
		           background: self class tooltipColor;
		           visibility: BlVisibility hidden;
		           addChild: tooltipLabel;
		           yourself.
	tooltip preventMeAndChildrenMouseEvents.
	^ tooltip
]

{ #category : 'simulating' }
FSBarChartElement >> patchAt: anIndex [
	"The patch of the anIndex-th bar given; horizontal bars are drawn the other way round"

	isHorizontal ifTrue: [ ^ chart artists first patches at: bars size + 1 - anIndex ].
	^ chart artists first patches at: anIndex
]

{ #category : 'drawing' }
FSBarChartElement >> plotOn: aChart [

	| drawn plot |
	bars ifEmpty: [ ^ self ].
	drawn := self drawnBars.
	isHorizontal
		ifTrue: [
			plot := aChart barhY: (drawn collect: [ :each | each key ]) width: (drawn collect: [ :each | each value asFloat ]).
			aChart xTickFormatter: [ :value | self amountTextOf: value ] ]
		ifFalse: [
			plot := aChart barX: (drawn collect: [ :each | each key ]) height: (drawn collect: [ :each | each value asFloat ]).
			aChart yTickFormatter: [ :value | self amountTextOf: value ] ].
	plot color: (drawn collect: colorBlock).
	plot
		whenPatch: BlMouseEnterEvent do: [ :event :patch | self showTooltip: (tipBlock value: (drawn at: patch bin)) over: patch ];
		whenPatch: BlMouseLeaveEvent do: [ :event :patch | self hideTooltipOver: patch ];
		whenPatch: BlPrimaryClickEvent do: [ :event :patch | clickBlock value: (drawn at: patch bin) ].
	aChart grid: true
]

{ #category : 'drawing' }
FSBarChartElement >> showTooltip: aString over: aPatch [

	| anchor |
	tooltipText := aString.
	tooltipLabel text: (aString asRopedText
		 fontSize: 12;
		 foreground: Color white;
		 yourself).
	aPatch opacity: 0.75.
	anchor := self globalPointToLocal: aPatch boundsInSpace asRectangle topCenter.
	tooltip
		position: (anchor x - 60 max: 0) @ (anchor y - 34 max: 0);
		visibility: BlVisibility visible
]

{ #category : 'api' }
FSBarChartElement >> tips: aBlock [
	"aBlock answers what the tooltip says over a bar, label -> amount"

	tipBlock := aBlock
]

{ #category : 'api' }
FSBarChartElement >> title [

	^ title
]

{ #category : 'api' }
FSBarChartElement >> title: aString [

	title := aString.
	chart title: title
]

{ #category : 'accessing' }
FSBarChartElement >> titleText [

	^ title
]

{ #category : 'accessing' }
FSBarChartElement >> tooltipText [
	"What the tooltip says, empty when it is hidden"

	^ tooltipText
]

{ #category : 'api' }
FSBarChartElement >> whenBarClickedDo: aBlock [
	"aBlock is given the bar clicked, label -> amount"

	clickBlock := aBlock
]
