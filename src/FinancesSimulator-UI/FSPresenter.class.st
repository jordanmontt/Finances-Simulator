"
I am a page of the app that shows FSFinances. I redraw myself after every change the finances announce, and stop listening when the window closes.

My subclasses fill their widgets in #refresh. Numbers that need an exchange rate the user has not entered show the reason instead (see #describe:).
"
Class {
	#name : 'FSPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'finances'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'private' }
FSPresenter >> card: aTitle with: aPresenter [
	"A titled block of the page: a small title above the presenter showing the value"

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (self titleLabel: aTitle) expand: false;
		  add: aPresenter expand: false;
		  yourself
]

{ #category : 'initialization' }
FSPresenter >> connectPresenters [

	super connectPresenters.
	finances whenChangedDo: [ self refresh ] for: self.
	self refresh
]

{ #category : 'private' }
FSPresenter >> describe: aBlock [
	"Answer the text aBlock answers, or, when an exchange rate is missing, why it cannot be shown"

	^ aBlock
		  on: FSMissingRate
		  do: [ :error | error messageText , ' yet: add it in Settings' ]
]

{ #category : 'private' }
FSPresenter >> monthNameOf: aMonth [

	| name |
	name := aMonth start monthName , ' ' , aMonth start year printString.
	(finances settings isAdaptation: aMonth) ifTrue: [ ^ name , ' (adaptation)' ].
	^ name
]

{ #category : 'private' }
FSPresenter >> newValueLabel [

	^ self newLabel
		  displayBold: [ :text | true ];
		  yourself
]

{ #category : 'updating' }
FSPresenter >> refresh [
	"Show the current state of the finances"

	self subclassResponsibility
]

{ #category : 'private' }
FSPresenter >> row: aTitle with: anInput [

	^ SpBoxLayout newLeftToRight
		  spacing: 8;
		  vAlignCenter;
		  add: (self newLabel
			   label: aTitle;
			   yourself)
		  width: 240;
		  add: anInput;
		  yourself
]

{ #category : 'private' }
FSPresenter >> section: aTitle with: aPresenter [
	"A titled part of the page that grows with it, such as a table"

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (self titleLabel: aTitle) expand: false;
		  add: aPresenter;
		  yourself
]

{ #category : 'initialization' }
FSPresenter >> setModelBeforeInitialization: aFinances [

	finances := aFinances
]

{ #category : 'updating' }
FSPresenter >> stopListening [

	finances unsubscribe: self
]

{ #category : 'private' }
FSPresenter >> titleLabel: aTitle [

	^ self newLabel
		  label: aTitle;
		  displayColor: [ :text | Color gray ];
		  yourself
]
