"
I test the bar chart: the bars it draws and what its tooltip says.
"
Class {
	#name : 'FSBarChartElementTest',
	#superclass : 'TestCase',
	#instVars : [
		'chart'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'tests' }
FSBarChartElementTest >> setUp [

	super setUp.
	chart := FSBarChartElement new
		         title: 'Spent (BOB)';
		         yourself
]

{ #category : 'tests' }
FSBarChartElementTest >> testClickingABarTellsWhichOne [

	| clicked |
	chart
		beHorizontal;
		bars: {
			('Rent' -> 6500).
			('Food' -> 5100) };
		whenBarClickedDo: [ :bar | clicked := bar ].
	chart clickBarAt: 2.
	self assert: clicked equals: 'Food' -> 5100
]

{ #category : 'tests' }
FSBarChartElementTest >> testColorsComeFromTheBars [

	chart
		colors: [ :bar |
			bar value < 0
				ifTrue: [ Color red ]
				ifFalse: [ Color green ] ];
		bars: {
			('Jan' -> -100).
			('Feb' -> 250) }.
	self assert: chart barColors equals: {
		Color red.
		Color green }
]

{ #category : 'tests' }
FSBarChartElementTest >> testDrawsTheBarsInTheirOrder [

	chart bars: {
		('Jan' -> 100).
		('Feb' -> 250) }.
	self assert: chart titleText equals: 'Spent (BOB)'.
	self assert: chart barLabels equals: #( 'Jan' 'Feb' )
]

{ #category : 'tests' }
FSBarChartElementTest >> testHorizontalBarsKeepTheFirstOnTop [
	"Bloc Plotter draws the first bar at the bottom: the chart turns them around, and the first bar given is still the first"

	chart
		beHorizontal;
		bars: {
			('Rent' -> 3500).
			('Food' -> 900) }.
	self assert: chart barLabels equals: #( 'Rent' 'Food' ).
	chart hoverBarAt: 1.
	self assert: chart tooltipText equals: 'Rent · 3,500 BOB'
]

{ #category : 'tests' }
FSBarChartElementTest >> testHoveringABarTellsItsValue [

	chart bars: {
		('Jan' -> 100).
		('Feb' -> 250) }.
	self assert: chart tooltipText equals: ''.
	chart hoverBarAt: 2.
	self assert: chart tooltipText equals: 'Feb · 250 BOB'.
	chart leaveBarAt: 2.
	self assert: chart tooltipText equals: ''
]

{ #category : 'tests' }
FSBarChartElementTest >> testNoBarsDrawsAnEmptyChart [

	chart bars: #(  ).
	self assert: chart barLabels isEmpty.
	self assert: chart titleText equals: 'Spent (BOB)'
]

{ #category : 'tests' }
FSBarChartElementTest >> testTipsCanSayMore [

	chart
		tips: [ :bar | bar key , ' is ' , bar value printString ];
		bars: { ('Jan' -> 100) }.
	chart hoverBarAt: 1.
	self assert: chart tooltipText equals: 'Jan is 100'
]
