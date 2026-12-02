"
I test the goal widget: its texts and how its bar is split.
"
Class {
	#name : 'FSGoalPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'goal'
	],
	#category : 'FinancesSimulator-UI-Tests-Widgets',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Widgets'
}

{ #category : 'running' }
FSGoalPresenterTest >> setUp [

	super setUp.
	goal := FSGoalPresenter new
]

{ #category : 'tests' }
FSGoalPresenterTest >> testABarIsFilledAsFarAsTheGoal [

	goal progress: 1 / 4.
	self assert: goal barWeights equals: {
		(1 / 4).
		(3 / 4) }
]

{ #category : 'tests' }
FSGoalPresenterTest >> testAFullBarIsOnlyFilled [

	goal progress: 1.
	self assert: goal barWeights equals: #( 1 )
]

{ #category : 'tests' }
FSGoalPresenterTest >> testAnEmptyBarIsOnlyTrack [

	goal progress: 0.
	self assert: goal barWeights equals: #(  )
]

{ #category : 'tests' }
FSGoalPresenterTest >> testProgressStaysBetweenNothingAndAll [

	goal progress: 3 / 2.
	self assert: goal progress equals: 1.
	goal progress: -1.
	self assert: goal progress equals: 0
]

{ #category : 'tests' }
FSGoalPresenterTest >> testTexts [

	goal
		title: 'Apartment';
		status: '13 %';
		detail: '10,624 of 80,000 USD';
		forecast: 'About 3.1 years at 1,922 USD a month'.
	self assert: goal statusText equals: '13 %'.
	self assert: goal detailText equals: '10,624 of 80,000 USD'.
	self assert: goal forecastText equals: 'About 3.1 years at 1,922 USD a month'
]
