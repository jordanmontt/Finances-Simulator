"
I am a savings goal on a card: its title and how far it is (like 13 %), a bar filled that far, what is saved and missing, and when it will be reached. A goal reached fills its bar in green.
"
Class {
	#name : 'FSGoalElement',
	#superclass : 'ToElement',
	#instVars : [
		'titleLabel',
		'statusLabel',
		'progressBar',
		'detailLabel',
		'forecastLabel',
		'progress'
	],
	#category : 'FinancesSimulator-Toplo-Widgets',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Widgets'
}

{ #category : 'accessing' }
FSGoalElement >> detail: aString [

	detailLabel text: aString
]

{ #category : 'accessing' }
FSGoalElement >> detailText [

	^ detailLabel string
]

{ #category : 'accessing' }
FSGoalElement >> forecast: aString [

	forecastLabel text: aString
]

{ #category : 'accessing' }
FSGoalElement >> forecastText [

	^ forecastLabel string
]

{ #category : 'initialization' }
FSGoalElement >> initialize [

	| header |
	super initialize.
	titleLabel := (FSLabel body: '')
		              bold;
		              yourself.
	statusLabel := FSLabel body: ''.
	progressBar := FSProgressBar new
		               constraintsDo: [ :c |
			               c horizontal matchParent.
			               c vertical exact: 12 ];
		               yourself.
	detailLabel := FSLabel detail: ''.
	forecastLabel := FSLabel detail: ''.
	header := ToElement new
		          layout: BlLinearLayout horizontal;
		          constraintsDo: [ :c |
			          c horizontal matchParent.
			          c vertical fitContent ];
		          addChildren: {
			          titleLabel.
			          (ToElement new constraintsDo: [ :c |
				           c horizontal matchParent.
				           c vertical exact: 1 ]).
			          statusLabel };
		          yourself.
	self
		layout: (BlLinearLayout vertical interspace: 6);
		padding: (BlInsets
			 top: 12
			 left: 14
			 bottom: 12
			 right: 14);
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical fitContent ];
		addChildren: {
			header.
			progressBar.
			detailLabel.
			forecastLabel }.
	self progress: 0
]

{ #category : 'accessing' }
FSGoalElement >> isReached [

	^ progress >= 1
]

{ #category : 'initialization' }
FSGoalElement >> newRawSkin [

	^ FSCardSkin new
]

{ #category : 'accessing' }
FSGoalElement >> progress [

	^ progress
]

{ #category : 'accessing' }
FSGoalElement >> progress: aNumber [
	"How far the goal is, from 0 to 1; a goal reached fills its bar in green"

	progress := aNumber.
	progressBar valueInPercentage: (aNumber min: 1) asFloat.
	progressBar barColorToken: (aNumber >= 1
		 ifTrue: [ #'fs-color-goal-reached' ]
		 ifFalse: [ #'fs-color-goal' ])
]

{ #category : 'accessing' }
FSGoalElement >> status: aString [

	statusLabel text: aString
]

{ #category : 'accessing' }
FSGoalElement >> statusText [

	^ statusLabel string
]

{ #category : 'accessing' }
FSGoalElement >> title: aString [

	titleLabel text: aString
]
