"
I am a tile showing one number at a glance: a small caption, the value in large type, and a detail line under it.
"
Class {
	#name : 'FSCardPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'captionLabel',
		'valueLabel',
		'detailLabel'
	],
	#category : 'FinancesSimulator-UI-Widgets',
	#package : 'FinancesSimulator-UI',
	#tag : 'Widgets'
}

{ #category : 'api' }
FSCardPresenter >> caption: aString [

	captionLabel label: aString
]

{ #category : 'accessing' }
FSCardPresenter >> captionText [

	^ captionLabel label
]

{ #category : 'layout' }
FSCardPresenter >> defaultLayout [
	"The padding is an inner box: the card's background covers only what is inside its own border"

	^ SpBoxLayout newTopToBottom
		  add: (SpBoxLayout newTopToBottom
			   borderWidth: 12;
			   spacing: 4;
			   add: captionLabel expand: false;
			   add: valueLabel expand: false;
			   add: detailLabel expand: false;
			   yourself);
		  yourself
]

{ #category : 'api' }
FSCardPresenter >> detail: aString [

	detailLabel label: aString
]

{ #category : 'accessing' }
FSCardPresenter >> detailText [

	^ detailLabel label
]

{ #category : 'initialization' }
FSCardPresenter >> initializePresenters [

	captionLabel := self newLabel
		                addStyle: 'fsCaption';
		                yourself.
	valueLabel := self newLabel
		              addStyle: 'fsValue';
		              yourself.
	detailLabel := self newLabel
		               addStyle: 'fsDetail';
		               yourself.
	self addStyle: 'fsCard'
]

{ #category : 'api' }
FSCardPresenter >> value: aString [

	valueLabel label: aString
]

{ #category : 'accessing' }
FSCardPresenter >> valueText [

	^ valueLabel label
]
