"
I am a page of the app. I show the user's finances and redraw myself after each change, until I am told to stop listening.

My subclasses build their parts once (#initializeParts) and fill them in #refresh. I give them the shared ways to write months, days and amounts, and to say why a number needs an exchange rate.
"
Class {
	#name : 'FSPage',
	#superclass : 'ToElement',
	#instVars : [
		'finances'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'instance creation' }
FSPage class >> on: aFinances [

	^ self new setFinances: aFinances
]

{ #category : 'instance creation' }
FSPage class >> title [
	"The page's name in the navigation"

	^ self subclassResponsibility
]

{ #category : 'building' }
FSPage >> chartCardOf: aChart height: aNumber [
	"A chart on a card, with room around it"

	^ ToElement new
		  layout: BlFrameLayout new;
		  padding: (BlInsets all: 8);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical exact: aNumber ];
		  addChild: aChart;
		  defaultSkin: FSCardSkin new;
		  yourself
]

{ #category : 'texts' }
FSPage >> count: aNumber of: aWord [
	"Like 1 movement or 3 movements"

	aNumber = 1 ifTrue: [ ^ '1 ' , aWord ].
	^ aNumber printString , ' ' , aWord , 's'
]

{ #category : 'texts' }
FSPage >> dayNameOf: aDate [
	"Like 31 Oct 2027"

	^ aDate dayOfMonth printString , ' ' , (aDate monthName first: 3) , ' ' , aDate year printString
]

{ #category : 'texts' }
FSPage >> describe: aBlock [
	"The text aBlock answers, or, when an exchange rate is missing, which one to add"

	^ aBlock
		  on: FSMissingRate
		  do: [ :error | error messageText , ' yet: add it in Settings' ]
]

{ #category : 'colors' }
FSPage >> expenseColor [

	^ Color fromHexString: 'D9822B'
]

{ #category : 'building' }
FSPage >> fillingCardOf: aChart weight: aNumber [
	"A chart card as high as its row, taking aNumber shares of its width"

	^ (self chartCardOf: aChart height: 0)
		  constraintsDo: [ :c |
			  c vertical matchParent.
			  c linear weight: aNumber ];
		  yourself
]

{ #category : 'building' }
FSPage >> fillingRowOf: someCards [
	"A row that shares the height of the page with the other rows"

	^ (self rowOf: someCards)
		  constraintsDo: [ :c | c vertical matchParent ];
		  yourself
]

{ #category : 'initialization' }
FSPage >> initialize [

	super initialize.
	self
		layout: (BlLinearLayout vertical interspace: 18);
		padding: (BlInsets all: 22);
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ]
]

{ #category : 'initialization' }
FSPage >> initializeParts [
	"Build the parts of the page once; #refresh fills them"

	self subclassResponsibility
]

{ #category : 'colors' }
FSPage >> lossColor [

	^ Color fromHexString: 'C0392B'
]

{ #category : 'texts' }
FSPage >> monthNameOf: aMonth [
	"Like October 2026 (adaptation)"

	| name |
	name := aMonth start monthName , ' ' , aMonth start year printString.
	(finances settings isAdaptation: aMonth) ifTrue: [ ^ name , ' (adaptation)' ].
	^ name
]

{ #category : 'colors' }
FSPage >> projectionColor [

	^ Color fromHexString: '9AB8C8'
]

{ #category : 'updating' }
FSPage >> refresh [
	"Show the current state of the finances"

	self subclassResponsibility
]

{ #category : 'building' }
FSPage >> rowOf: someElements [
	"Elements side by side, sharing the width"

	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 12);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: someElements;
		  yourself
]

{ #category : 'colors' }
FSPage >> savingColor [

	^ Color fromHexString: '2E7D9A'
]

{ #category : 'building' }
FSPage >> section: aTitle explained: anExplanationLabel with: anElement [
	"A titled part of the page, with a grey line saying what it shows"

	^ ToElement new
		  layout: (BlLinearLayout vertical interspace: 4);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  (FSLabel heading: aTitle).
			  (anExplanationLabel
				   margin: (BlInsets
					    top: 0
					    left: 0
					    bottom: 6
					    right: 0);
				   yourself).
			  anElement };
		  yourself
]

{ #category : 'initialization' }
FSPage >> setFinances: aFinances [

	finances := aFinances.
	self initializeParts.
	finances whenChangedDo: [ self refresh ] for: self.
	self refresh
]

{ #category : 'texts' }
FSPage >> shortNameOf: aMonth [
	"Like Oct 2026"

	^ (aMonth start monthName first: 3) , ' ' , aMonth start year printString
]

{ #category : 'updating' }
FSPage >> stopFilterOf: aSelect [
	"PATCH: Toplo v0.12.1 forks a filter process for every select and never stops it; uninstalling the filter does. See docs/PATCHES.md"

	aSelect sieve onUninstalledIn: aSelect popupListElement
]

{ #category : 'updating' }
FSPage >> stopListening [

	finances unsubscribe: self
]

{ #category : 'texts' }
FSPage >> valueOf: aBlock [
	"A number that needs a missing exchange rate shows a dash; its detail says which rate"

	^ aBlock
		  on: FSMissingRate
		  do: [ '—' ]
]
