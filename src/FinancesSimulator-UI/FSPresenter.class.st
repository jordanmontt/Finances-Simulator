"
I am a page of the app that shows FSFinances. I redraw myself after every change the finances announce, and stop listening when the window closes.

My subclasses fill their widgets in #refresh. Numbers that need an exchange rate the user has not entered show the reason instead (see #describe:).
"
Class {
	#name : 'FSPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'finances',
		'messageLabel'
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

{ #category : 'private' }
FSPresenter >> cardsLayoutOf: someCards [

	^ someCards
		  inject: (SpBoxLayout newLeftToRight
			   spacing: 12;
			   yourself)
		  into: [ :row :each |
			  row add: each.
			  row ]
]

{ #category : 'private' }
FSPresenter >> clearMessage [

	self reportDone: ''
]

{ #category : 'private' }
FSPresenter >> column: aTitle evaluated: aBlock [
	"The tables keep the order the page gives them; sorting their text would put 10 Jan before 2 Jan"

	^ (SpStringTableColumn title: aTitle evaluated: aBlock)
		  beNotSortable;
		  yourself
]

{ #category : 'private' }
FSPresenter >> column: aTitle width: aNumber evaluated: aBlock [

	^ (self column: aTitle evaluated: aBlock)
		  width: aNumber;
		  yourself
]

{ #category : 'initialization' }
FSPresenter >> connectPresenters [

	super connectPresenters.
	finances whenChangedDo: [ self refresh ] for: self.
	self refresh
]

{ #category : 'private' }
FSPresenter >> dayNameOf: aDate [
	"Like 31 Oct 2027"

	^ aDate dayOfMonth printString , ' ' , (aDate monthName first: 3) , ' ' , aDate year printString
]

{ #category : 'private' }
FSPresenter >> describe: aBlock [
	"Answer the text aBlock answers, or, when an exchange rate is missing, why it cannot be shown"

	^ aBlock
		  on: FSMissingRate
		  do: [ :error | error messageText , ' yet: add it in Settings' ]
]

{ #category : 'private' }
FSPresenter >> detailLabel: aString [

	^ self newLabel
		  label: aString;
		  addStyle: 'fsDetail';
		  yourself
]

{ #category : 'private' }
FSPresenter >> fillerColumn [
	"An empty last column: the table gives it the width left, so the others keep theirs"

	^ self column: '' evaluated: [ :each | '' ]
]

{ #category : 'private' }
FSPresenter >> headingLabel: aTitle [

	^ self newLabel
		  label: aTitle;
		  addStyle: 'fsHeading';
		  yourself
]

{ #category : 'accessing' }
FSPresenter >> mainActions [
	"The labels of the buttons that stand out, in the order of the page"

	^ (self presenters select: [ :each | each styles includes: 'fsPrimary' ]) collect: [ :each | each label ]
]

{ #category : 'testing' }
FSPresenter >> messageIsError [

	^ messageLabel styles includes: 'fsError'
]

{ #category : 'accessing' }
FSPresenter >> messageText [

	^ messageLabel label
]

{ #category : 'private' }
FSPresenter >> monthNameOf: aMonth [

	| name |
	name := aMonth start monthName , ' ' , aMonth start year printString.
	(finances settings isAdaptation: aMonth) ifTrue: [ ^ name , ' (adaptation)' ].
	^ name
]

{ #category : 'private' }
FSPresenter >> newMainButton [
	"The button of the page's main action, which stands out from the others"

	^ self newButton
		  addStyle: 'fsPrimary';
		  yourself
]

{ #category : 'private' }
FSPresenter >> newMessageLabel [
	"Where a page says how its last action went, under the form"

	messageLabel := self newLabel.
	^ messageLabel
]

{ #category : 'private' }
FSPresenter >> newValueLabel [

	^ self newLabel
		  displayBold: [ :text | true ];
		  yourself
]

{ #category : 'private' }
FSPresenter >> numberColumn: aTitle width: aNumber evaluated: aBlock [

	^ (self column: aTitle width: aNumber evaluated: aBlock)
		  displayAlignment: [ :each | SpColumnAlignment right ];
		  yourself
]

{ #category : 'updating' }
FSPresenter >> refresh [
	"Show the current state of the finances"

	self subclassResponsibility
]

{ #category : 'private' }
FSPresenter >> reportDone: aString [

	messageLabel
		label: aString;
		removeStyle: 'fsError';
		addStyle: 'fsDone'
]

{ #category : 'private' }
FSPresenter >> reportError: aString [

	messageLabel
		label: aString;
		removeStyle: 'fsDone';
		addStyle: 'fsError'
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
FSPresenter >> section: aTitle explained: anExplanation with: aPresenter [
	"A titled part of the page that grows with it, with a line saying what it shows"

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (self headingLabel: aTitle) expand: false;
		  add: (self detailLabel: anExplanation) expand: false;
		  add: aPresenter;
		  yourself
]

{ #category : 'private' }
FSPresenter >> section: aTitle with: aPresenter [
	"A titled part of the page that grows with it, such as a table"

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: (self headingLabel: aTitle) expand: false;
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
		  addStyle: 'fsCaption';
		  yourself
]
