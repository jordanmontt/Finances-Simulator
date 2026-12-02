"
I am a card with one key number: a small caption, the number in large type and a grey line saying what it is made of.
"
Class {
	#name : 'FSCardElement',
	#superclass : 'ToElement',
	#instVars : [
		'captionLabel',
		'valueLabel',
		'detailLabel'
	],
	#category : 'FinancesSimulator-Toplo-Widgets',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Widgets'
}

{ #category : 'accessing' }
FSCardElement >> caption: aString [

	captionLabel text: aString
]

{ #category : 'accessing' }
FSCardElement >> captionText [

	^ captionLabel string
]

{ #category : 'accessing' }
FSCardElement >> detail: aString [

	detailLabel text: aString
]

{ #category : 'accessing' }
FSCardElement >> detailText [

	^ detailLabel string
]

{ #category : 'initialization' }
FSCardElement >> initialize [

	super initialize.
	captionLabel := FSLabel caption: ''.
	valueLabel := FSLabel number: ''.
	detailLabel := FSLabel detail: ''.
	self
		layout: (BlLinearLayout vertical interspace: 4);
		padding: (BlInsets
			 top: 12
			 left: 14
			 bottom: 12
			 right: 14);
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical fitContent ];
		addChildren: {
			captionLabel.
			valueLabel.
			detailLabel }
]

{ #category : 'initialization' }
FSCardElement >> newRawSkin [

	^ FSCardSkin new
]

{ #category : 'accessing' }
FSCardElement >> value: aString [

	valueLabel text: aString
]

{ #category : 'accessing' }
FSCardElement >> valueColorToken: aSymbol [
	"Like #'fs-color-gain' for money saved"

	valueLabel colorToken: aSymbol
]

{ #category : 'accessing' }
FSCardElement >> valueText [

	^ valueLabel string
]
