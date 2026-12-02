"
I test the chart widget: the bars it draws, in which order, and what its tooltip says.
"
Class {
	#name : 'FSChartPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'chart'
	],
	#category : 'FinancesSimulator-UI-Tests-Widgets',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Widgets'
}

{ #category : 'running' }
FSChartPresenterTest >> setUp [

	super setUp.
	chart := FSChartPresenter new
		         title: 'Spent (BOB)';
		         yourself
]

{ #category : 'tests' }
FSChartPresenterTest >> testDrawsTheBarsInTheirOrder [

	chart bars: {
		('Jan' -> 100).
		('Feb' -> 250) }.
	self assert: chart titleText equals: 'Spent (BOB)'.
	self assert: chart barLabels equals: #( 'Jan' 'Feb' )
]

{ #category : 'tests' }
FSChartPresenterTest >> testHorizontalBarsKeepTheFirstOnTop [
	"Bloc Plotter draws the first bar at the bottom: the widget turns them around, and the first bar given is still the first"

	chart
		beHorizontal;
		bars: {
			('Rent' -> 3500).
			('Food' -> 900) }.
	self assert: chart barLabels equals: #( 'Rent' 'Food' ).
	chart hoverBarAt: 1.
	self assert: chart tooltipText equals: 'Rent · 3,500.00 BOB'
]

{ #category : 'tests' }
FSChartPresenterTest >> testHoveringABarTellsItsValue [

	chart bars: {
		('Jan' -> 100).
		('Feb' -> 250) }.
	self assert: chart tooltipText equals: ''.
	chart hoverBarAt: 2.
	self assert: chart tooltipText equals: 'Feb · 250.00 BOB'.
	chart leaveBarAt: 2.
	self assert: chart tooltipText equals: ''
]

{ #category : 'tests' }
FSChartPresenterTest >> testNoBarsDrawsAnEmptyChart [

	chart bars: #(  ).
	self assert: chart barLabels isEmpty.
	self assert: chart titleText equals: 'Spent (BOB)'
]

{ #category : 'tests' }
FSChartPresenterTest >> testTipsCanSayMore [

	chart
		tips: [ :bar | bar key , ' is ' , bar value printString ];
		bars: { ('Jan' -> 100) }.
	chart hoverBarAt: 1.
	self assert: chart tooltipText equals: 'Jan is 100'
]
