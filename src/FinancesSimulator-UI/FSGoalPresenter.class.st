"
I show how far a goal is: its title with its status on the right (like ""45 %"" or ""100 % · complete""), a rounded bar, and a detail line.

The bar is drawn with Bloc (through SpBlocPresenter), because the progress bar of Spec's Morphic backend always prints its own percentage above the bar and cannot be styled like the rest of the page.
"
Class {
	#name : 'FSGoalPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'titleLabel',
		'statusLabel',
		'bar',
		'detailLabel',
		'progress',
		'forecastLabel'
	],
	#category : 'FinancesSimulator-UI-Widgets',
	#package : 'FinancesSimulator-UI',
	#tag : 'Widgets'
}

{ #category : 'accessing' }
FSGoalPresenter >> barWeights [

	^ bar blocElement children collect: [ :each | each constraints linear weight ] as: Array
]

{ #category : 'layout' }
FSGoalPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: (SpBoxLayout newLeftToRight
			   add: titleLabel;
			   add: statusLabel expand: false;
			   yourself)
		  expand: false;
		  add: bar height: 10;
		  add: detailLabel expand: false;
		  add: forecastLabel expand: false;
		  yourself
]

{ #category : 'api' }
FSGoalPresenter >> detail: aString [

	detailLabel label: aString
]

{ #category : 'accessing' }
FSGoalPresenter >> detailText [

	^ detailLabel label
]

{ #category : 'api' }
FSGoalPresenter >> forecast: aString [

	forecastLabel label: aString
]

{ #category : 'accessing' }
FSGoalPresenter >> forecastText [

	^ forecastLabel label
]

{ #category : 'initialization' }
FSGoalPresenter >> initializePresenters [

	titleLabel := self newLabel
		              addStyle: 'fsHeading';
		              yourself.
	statusLabel := self newLabel
		               addStyle: 'fsHeading';
		               yourself.
	bar := self instantiate: SpBlocPresenter.
	detailLabel := self newLabel.
	forecastLabel := self newLabel
		                 addStyle: 'fsDetail';
		                 yourself.
	self progress: 0
]

{ #category : 'drawing' }
FSGoalPresenter >> newBar [
	"A rounded track, filled from the left as far as the goal is. The fill and the empty rest share the track by weight; a part of no width is left out, since Bloc would stretch it"

	| track |
	track := BlElement new
		         layout: BlLinearLayout horizontal;
		         constraintsDo: [ :c |
			         c horizontal matchParent.
			         c vertical matchParent ];
		         background: (Color gray alpha: 0.25);
		         geometry: (BlRoundedRectangleGeometry cornerRadius: 5);
		         yourself.
	progress = 0 ifTrue: [ ^ track ].
	track addChild: ((self newBarPart: progress)
		 background: (Color fromHexString: (progress = 1
			   ifTrue: [ '2E9A5B' ]
			   ifFalse: [ '2E7D9A' ]));
		 yourself).
	progress < 1 ifTrue: [ track addChild: (self newBarPart: 1 - progress) ].
	^ track
]

{ #category : 'drawing' }
FSGoalPresenter >> newBarPart: aWeight [

	^ BlElement new
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical matchParent.
			  c linear weight: aWeight ];
		  geometry: (BlRoundedRectangleGeometry cornerRadius: 5);
		  yourself
]

{ #category : 'accessing' }
FSGoalPresenter >> progress [

	^ progress
]

{ #category : 'api' }
FSGoalPresenter >> progress: aFraction [
	"How far the goal is, from 0 to 1"

	progress := (aFraction max: 0) min: 1.
	bar blocElement: self newBar
]

{ #category : 'api' }
FSGoalPresenter >> status: aString [

	statusLabel label: aString
]

{ #category : 'accessing' }
FSGoalPresenter >> statusText [

	^ statusLabel label
]

{ #category : 'api' }
FSGoalPresenter >> title: aString [

	titleLabel label: aString
]
