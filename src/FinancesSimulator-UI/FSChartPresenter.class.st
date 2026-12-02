"
I show one bar chart, drawn with Bloc Plotter, with a tooltip telling the value of the bar under the mouse.

Set my title, colors and tips, then give me the bars: label -> amount in bolivianos. Horizontal bars keep the first one on top.
"
Class {
	#name : 'FSChartPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'canvas',
		'title',
		'bars',
		'isHorizontal',
		'colorBlock',
		'tipBlock',
		'chart',
		'tooltip',
		'tooltipLabel',
		'tooltipText'
	],
	#category : 'FinancesSimulator-UI-Widgets',
	#package : 'FinancesSimulator-UI',
	#tag : 'Widgets'
}

{ #category : 'drawing' }
FSChartPresenter >> amountTextOf: aNumber [
	"Tick labels in thousands keep the axes narrow: 12,500 is 12.5k"

	aNumber abs < 1000 ifTrue: [ ^ aNumber rounded printString ].
	^ (aNumber / 1000 printShowingDecimalPlaces: 1) , 'k'
]

{ #category : 'accessing' }
FSChartPresenter >> barLabels [

	^ bars collect: [ :each | each key ]
]

{ #category : 'api' }
FSChartPresenter >> bars: someBars [
	"Draw someBars, label -> amount, in this order"

	bars := someBars asArray.
	self draw
]

{ #category : 'api' }
FSChartPresenter >> beHorizontal [

	isHorizontal := true
]

{ #category : 'api' }
FSChartPresenter >> colors: aBlock [
	"aBlock answers the color of a bar, label -> amount"

	colorBlock := aBlock
]

{ #category : 'layout' }
FSChartPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: canvas;
		  yourself
]

{ #category : 'drawing' }
FSChartPresenter >> draw [

	| figure |
	figure := BpFigure new
		          rows: 1 columns: 1;
		          constraintsDo: [ :c |
			          c horizontal matchParent.
			          c vertical matchParent ];
		          yourself.
	chart := figure chartAtRow: 1 column: 1.
	chart title: title.
	self plotOn: chart.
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
FSChartPresenter >> drawnBars [
	"Bloc Plotter draws horizontal bars from the bottom up"

	isHorizontal ifTrue: [ ^ bars reversed ].
	^ bars
]

{ #category : 'drawing' }
FSChartPresenter >> hideTooltipOver: aPatch [

	tooltipText := ''.
	aPatch opacity: 1.
	tooltip visibility: BlVisibility hidden
]

{ #category : 'simulating' }
FSChartPresenter >> hoverBarAt: anIndex [

	(self patchAt: anIndex) dispatchEvent: BlMouseEnterEvent new
]

{ #category : 'initialization' }
FSChartPresenter >> initializePresenters [

	canvas := self instantiate: SpBlocPresenter.
	title := ''.
	bars := #(  ).
	isHorizontal := false.
	colorBlock := [ :bar | Color fromHexString: '2E7D9A' ].
	tipBlock := [ :bar | bar key , ' · ' , (FSMoney bob: bar value) printString ].
	tooltipText := ''
]

{ #category : 'simulating' }
FSChartPresenter >> leaveBarAt: anIndex [

	(self patchAt: anIndex) dispatchEvent: BlMouseLeaveEvent new
]

{ #category : 'drawing' }
FSChartPresenter >> newTooltip [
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

{ #category : 'drawing' }
FSChartPresenter >> patchAt: anIndex [
	"The patch of the anIndex-th bar given; horizontal bars are drawn the other way round"

	isHorizontal ifTrue: [ ^ chart artists first patches at: bars size + 1 - anIndex ].
	^ chart artists first patches at: anIndex
]

{ #category : 'drawing' }
FSChartPresenter >> plotOn: aChart [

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
		whenPatch: BlMouseLeaveEvent do: [ :event :patch | self hideTooltipOver: patch ].
	aChart grid: true
]

{ #category : 'drawing' }
FSChartPresenter >> showTooltip: aString over: aPatch [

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

{ #category : 'api' }
FSChartPresenter >> tips: aBlock [
	"aBlock answers what the tooltip says over a bar, label -> amount"

	tipBlock := aBlock
]

{ #category : 'api' }
FSChartPresenter >> title: aString [

	title := aString
]

{ #category : 'accessing' }
FSChartPresenter >> titleText [

	^ title
]

{ #category : 'accessing' }
FSChartPresenter >> tooltipText [
	"What the tooltip says, empty when it is hidden"

	^ tooltipText
]
