"
I am a label of the app, in one of its kinds of text: a caption, a large value, a heading, a grey detail or plain text. My colour is the theme token I am given (#colorToken:), so a value can turn green or red with the theme's colours.
"
Class {
	#name : 'FSLabel',
	#superclass : 'ToLabel',
	#instVars : [
		'colorToken',
		'isBold'
	],
	#category : 'FinancesSimulator-Toplo-Widgets',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Widgets'
}

{ #category : 'instance creation' }
FSLabel class >> body: aString [

	^ self text: aString size: 13 colorToken: #'color-text'
]

{ #category : 'instance creation' }
FSLabel class >> caption: aString [

	^ self text: aString size: 12 colorToken: #'fs-color-text-secondary'
]

{ #category : 'instance creation' }
FSLabel class >> detail: aString [

	^ self text: aString size: 12 colorToken: #'fs-color-text-secondary'
]

{ #category : 'instance creation' }
FSLabel class >> heading: aString [

	^ (self text: aString size: 15 colorToken: #'color-text')
		  bold;
		  yourself
]

{ #category : 'instance creation' }
FSLabel class >> number: aString [
	"A key number, in large type"

	^ (self text: aString size: 22 colorToken: #'color-text')
		  bold;
		  yourself
]

{ #category : 'instance creation' }
FSLabel class >> text: aString size: aNumber colorToken: aSymbol [

	^ self new
		  text: aString;
		  fontSize: aNumber;
		  colorToken: aSymbol;
		  yourself
]

{ #category : 'configuring' }
FSLabel >> beWrapped [
	"As wide as my parent, my words going on to the next line when they reach its edge"

	self hMatchParent.
	self restoreTextAfter: [ self innerElement: FSWrappingLabelInnerElement new ]
]

{ #category : 'accessing' }
FSLabel >> bold [
	"Kept, so that my skin makes me bold again after the theme sets the font weight"

	isBold := true.
	super bold
]

{ #category : 'accessing' }
FSLabel >> colorToken [

	^ colorToken
]

{ #category : 'accessing' }
FSLabel >> colorToken: aSymbol [
	"The theme token of my colour, like #'fs-color-text-secondary'"

	colorToken = aSymbol ifTrue: [ ^ self ].
	colorToken := aSymbol.
	self requestNewSkin
]

{ #category : 'accessing' }
FSLabel >> initialize [

	super initialize.
	isBold := false
]

{ #category : 'accessing' }
FSLabel >> isBold [

	^ isBold
]

{ #category : 'accessing' }
FSLabel >> newRawSkin [

	^ FSLabelSkin new
]

{ #category : 'accessing' }
FSLabel >> string [

	^ self text asString
]
