"
I am the Movements page: the movements imported from Money Manager, newest first, filtered by month, type and category. Cards add up what is shown, and a chart shows what the month cost by category; clicking a category shows its movements.

Each filter offers label -> condition pairs, the first one letting everything through.
"
Class {
	#name : 'FSMovementsPage',
	#superclass : 'FSPage',
	#instVars : [
		'monthFilter',
		'typeFilter',
		'categoryFilter',
		'countLabel',
		'cards',
		'list',
		'categoryChart',
		'rows'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'accessing' }
FSMovementsPage class >> title [

	^ 'Movements'
]

{ #category : 'rows' }
FSMovementsPage >> account: anAccountText note: aNote [

	aNote isEmpty ifTrue: [ ^ anAccountText ].
	^ anAccountText , ' · ' , aNote
]

{ #category : 'rows' }
FSMovementsPage >> amountColorTokenOf: aMovement [

	aMovement isTransfer ifTrue: [ ^ #'fs-color-text-secondary' ].
	aMovement isIncome ifTrue: [ ^ #'fs-color-gain' ].
	^ #'color-text'
]

{ #category : 'rows' }
FSMovementsPage >> amountTextOf: aMovement [

	| amount |
	aMovement isTransfer ifTrue: [ ^ self transferAmountOf: aMovement ].
	amount := aMovement signedAmount.
	amount isPositive ifTrue: [ ^ '+' , amount printString ].
	^ amount printString
]

{ #category : 'accessing' }
FSMovementsPage >> cardCaptions [

	^ cards collect: [ :each | each captionText ]
]

{ #category : 'accessing' }
FSMovementsPage >> cardDetails [

	^ cards collect: [ :each | each detailText ]
]

{ #category : 'accessing' }
FSMovementsPage >> cardValues [

	^ cards collect: [ :each | each valueText ]
]

{ #category : 'accessing' }
FSMovementsPage >> categoryChart [

	^ categoryChart
]

{ #category : 'accessing' }
FSMovementsPage >> categoryFilterNames [

	^ (self optionsOf: categoryFilter) collect: [ :each | each key ]
]

{ #category : 'rows' }
FSMovementsPage >> categoryOf: aMovement [

	aMovement subcategory isEmpty ifTrue: [ ^ aMovement category ].
	^ aMovement category , ' · ' , aMovement subcategory
]

{ #category : 'options' }
FSMovementsPage >> categoryOptions [

	| categories |
	categories := ((finances movements reject: [ :each | each isTransfer ]) collect: [ :each | each category ]) asSet asArray sort.
	^ { ('All categories' -> [ :movement | true ]) }
	  ,
	  (categories collect: [ :category | category -> [ :movement | movement isTransfer not and: [ movement category = category ] ] ])
]

{ #category : 'rows' }
FSMovementsPage >> cellsOf: aMovement [
	"Date, what it is, the account and the note, and the amount"

	aMovement isTransfer ifTrue: [
		^ {
			  (self dayNameOf: aMovement date).
			  aMovement typeName.
			  (self account: aMovement fromAccount name , ' → ' , aMovement toAccount name note: aMovement note).
			  (self amountTextOf: aMovement) } ].
	^ {
		  (self dayNameOf: aMovement date).
		  (self categoryOf: aMovement).
		  (self account: aMovement account name note: aMovement note).
		  (self amountTextOf: aMovement) }
]

{ #category : 'filters' }
FSMovementsPage >> choiceOf: aFilter [
	"The label -> condition pair chosen"

	^ aFilter popupListElement dataAccessor at: aFilter selectionModel selectedIndexes first
]

{ #category : 'texts' }
FSMovementsPage >> count: aNumber of: aWord [
	"Like 1 movement or 3 movements"

	aNumber = 1 ifTrue: [ ^ '1 ' , aWord ].
	^ aNumber printString , ' ' , aWord , 's'
]

{ #category : 'accessing' }
FSMovementsPage >> countText [

	^ countLabel string
]

{ #category : 'filters' }
FSMovementsPage >> filters [

	^ {
		  monthFilter.
		  typeFilter.
		  categoryFilter }
]

{ #category : 'filters' }
FSMovementsPage >> hasChoice: aFilter [

	^ aFilter selectionModel selectedIndexes isNotEmpty
]

{ #category : 'initialization' }
FSMovementsPage >> initializeParts [

	rows := #(  ).
	monthFilter := self newFilterWidth: 200.
	typeFilter := self newFilterWidth: 150.
	categoryFilter := self newFilterWidth: 200.
	typeFilter popupListElement dataAccessor addAll: self typeOptions.
	typeFilter selecter selectIndex: 1.
	countLabel := FSLabel detail: ''.
	cards := (1 to: 3) collect: [ :each | FSCardElement new ].
	list := ToListElement new
		        useScrollbar: true;
		        nodeBuilder: [ :node :movement :holder | node addChild: (self newRowOf: movement) ];
		        yourself.
	categoryChart := FSBarChartElement new
		                 beHorizontal;
		                 title: 'Spent by category, BOB';
		                 colors: [ :bar | self expenseColor ];
		                 whenBarClickedDo: [ :bar | self selectCategoryNamed: bar key ];
		                 yourself.
	self addChildren: {
		self newFilterBar.
		(self rowOf: cards).
		(self fillingRowOf: {
			 self newListCard.
			 (self fillingCardOf: categoryChart weight: 1) }) }
]

{ #category : 'accessing' }
FSMovementsPage >> listHasScrollBar [

	^ list useScrollbar
]

{ #category : 'accessing' }
FSMovementsPage >> listedRowCount [

	^ list dataAccessor size
]

{ #category : 'accessing' }
FSMovementsPage >> monthFilterNames [

	^ (self optionsOf: monthFilter) collect: [ :each | each key ]
]

{ #category : 'options' }
FSMovementsPage >> monthOptions [

	^ { ('All months' -> [ :movement | true ]) }
	  , (finances months reversed collect: [ :month | (self monthNameOf: month) -> [ :movement | movement month = month ] ])
]

{ #category : 'rows' }
FSMovementsPage >> newAmountLabelOf: aMovement [
	"An income in bold green, a transfer in grey"

	| label |
	label := FSLabel text: (self amountTextOf: aMovement) size: 13 colorToken: (self amountColorTokenOf: aMovement).
	aMovement isIncome ifTrue: [ label bold ].
	^ label
]

{ #category : 'initialization' }
FSMovementsPage >> newFilterBar [
	"The filters, and on the right how many movements they let through"

	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 8) alignCenterLeft;
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  monthFilter.
			  typeFilter.
			  categoryFilter.
			  (ToElement new constraintsDo: [ :c |
				   c horizontal matchParent.
				   c vertical exact: 1 ]).
			  countLabel };
		  yourself
]

{ #category : 'initialization' }
FSMovementsPage >> newFilterWidth: aNumber [
	"A drop-down list of label -> condition pairs; choosing one shows the movements again"

	| select |
	select := ToSingleSelectElement new.
	select
		filtrable: false;
		dataViewBuilder: [ :view :option | view addChild: (ToLabel text: option key) ];
		constraintsDo: [ :c | c horizontal exact: aNumber ].
	select popupListElement nodeBuilder: [ :node :option :holder | node addChild: (ToLabel text: option key) ].
	select addEventHandlerOn: ToSelectChangedEvent do: [ :event | self updateRows ].
	^ select
]

{ #category : 'initialization' }
FSMovementsPage >> newListCard [
	"The movements on a card, under a header; it takes most of the row"

	^ ToElement new
		  layout: (BlLinearLayout vertical interspace: 8);
		  padding: (BlInsets
			   top: 12
			   left: 14
			   bottom: 12
			   right: 14);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical matchParent.
			  c linear weight: 1.6 ];
		  addChildren: {
			  (self rowOfDate: (FSLabel caption: 'Date') movement: (FSLabel caption: 'Movement') amount: (FSLabel caption: 'Amount')).
			  list };
		  defaultSkin: FSCardSkin new;
		  yourself
]

{ #category : 'initialization' }
FSMovementsPage >> newRowOf: aMovement [
	"What it is on top, the account and the note below in grey"

	| cells |
	cells := self cellsOf: aMovement.
	^ self
		  rowOfDate: (FSLabel body: cells first)
		  movement: (ToElement new
			   layout: (BlLinearLayout vertical interspace: 2);
			   constraintsDo: [ :c | c vertical fitContent ];
			   addChildren: {
				   (FSLabel body: cells second).
				   (FSLabel detail: cells third) };
			   yourself)
		  amount: (self newAmountLabelOf: aMovement)
]

{ #category : 'filters' }
FSMovementsPage >> optionsOf: aFilter [

	| data |
	data := aFilter popupListElement dataAccessor.
	^ (1 to: data size) collect: [ :index | data at: index ]
]

{ #category : 'filters' }
FSMovementsPage >> refill: aFilter with: someOptions choosingFirst: anIndex [
	"Keep the option with the same label chosen, when there still is one; the first time, choose the one at anIndex"

	| previous data |
	previous := (self hasChoice: aFilter)
		            ifTrue: [ (self choiceOf: aFilter) key ]
		            ifFalse: [ (someOptions at: (anIndex min: someOptions size)) key ].
	data := aFilter popupListElement dataAccessor.
	data removeAll.
	data addAll: someOptions.
	aFilter selecter selectIndex: ((someOptions findFirst: [ :each | each key = previous ]) max: 1)
]

{ #category : 'updating' }
FSMovementsPage >> refresh [
	"The latest month is shown first; All months stays the first option"

	self refill: monthFilter with: self monthOptions choosingFirst: 2.
	self refill: categoryFilter with: self categoryOptions choosingFirst: 1.
	self updateRows
]

{ #category : 'updating' }
FSMovementsPage >> refreshCards [
	"What the shown movements add up to"

	| incomes expenses |
	incomes := rows select: [ :each | each isIncome ].
	expenses := rows select: [ :each | each isExpense ].
	self
		show: [
			| income |
			income := finances bolivianosOf: incomes.
			(cards at: 1)
				value: (income isZero
					 ifTrue: [ income wholeString ]
					 ifFalse: [ '+' , income wholeString ]);
				valueColorToken: (income isZero
					 ifTrue: [ #'color-text' ]
					 ifFalse: [ #'fs-color-gain' ]);
				detail: (self count: incomes size of: 'income') ]
		on: (cards at: 1)
		captioned: 'Income'.
	self
		show: [
			(cards at: 2)
				value: (finances bolivianosOf: expenses) wholeString;
				detail: (self count: expenses size of: 'expense') ]
		on: (cards at: 2)
		captioned: 'Spent'.
	(cards at: 3)
		caption: 'Transfers';
		value: (rows count: [ :each | each isTransfer ]) printString;
		detail: 'Between your accounts'
]

{ #category : 'updating' }
FSMovementsPage >> refreshCategoryChart [
	"What the chosen month cost by category, whatever the type and category chosen"

	| month |
	month := (self choiceOf: monthFilter) value.
	categoryChart bars:
		([ (finances livingExpensesByCategoryOf: (finances movements select: month)) collect: [ :each | each key -> each value amount ] ]
			 on: FSMissingRate
			 do: [ #(  ) ])
]

{ #category : 'initialization' }
FSMovementsPage >> rowOfDate: aDateLabel movement: aMovementElement amount: anAmountLabel [
	"The date in a fixed width, so the movements line up; the amount on the right, clear of the scroll bar"

	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 12);
		  padding: (BlInsets
			   top: 4
			   left: 0
			   bottom: 4
			   right: 16);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  (aDateLabel
				   constraintsDo: [ :c | c horizontal exact: 90 ];
				   yourself).
			  (aMovementElement
				   constraintsDo: [ :c | c horizontal matchParent ];
				   yourself).
			  anAmountLabel };
		  yourself
]

{ #category : 'accessing' }
FSMovementsPage >> rows [

	^ rows
]

{ #category : 'filters' }
FSMovementsPage >> select: aName in: aFilter [

	aFilter selecter selectIndex: ((self optionsOf: aFilter) findFirst: [ :each | each key = aName ])
]

{ #category : 'filters' }
FSMovementsPage >> selectCategoryNamed: aString [

	self select: aString in: categoryFilter
]

{ #category : 'filters' }
FSMovementsPage >> selectMonthNamed: aString [

	self select: aString in: monthFilter
]

{ #category : 'filters' }
FSMovementsPage >> selectTypeNamed: aString [

	self select: aString in: typeFilter
]

{ #category : 'accessing' }
FSMovementsPage >> selectedCategoryName [

	^ (self choiceOf: categoryFilter) key
]

{ #category : 'accessing' }
FSMovementsPage >> selectedMonthName [

	^ (self choiceOf: monthFilter) key
]

{ #category : 'updating' }
FSMovementsPage >> show: aBlock on: aCard captioned: aString [
	"When an exchange rate is missing, the card says which one"

	aCard caption: aString.
	aBlock
		on: FSMissingRate
		do: [ :error |
			aCard
				value: '—';
				valueColorToken: #'color-text';
				detail: error messageText , ' yet: add it in Settings' ]
]

{ #category : 'updating' }
FSMovementsPage >> stopListening [
	"PATCH: Toplo v0.12.1 forks a filter process for every select and never stops it; uninstalling the filter does. See docs/PATCHES.md"

	super stopListening.
	self filters do: [ :each | each sieve onUninstalledIn: each popupListElement ]
]

{ #category : 'rows' }
FSMovementsPage >> transferAmountOf: aTransfer [

	aTransfer amountOut = aTransfer amountIn ifTrue: [ ^ aTransfer amountOut printString ].
	^ aTransfer amountOut printString , ' → ' , aTransfer amountIn printString
]

{ #category : 'accessing' }
FSMovementsPage >> typeFilterNames [

	^ (self optionsOf: typeFilter) collect: [ :each | each key ]
]

{ #category : 'options' }
FSMovementsPage >> typeOptions [

	^ {
		  ('All types' -> [ :movement | true ]).
		  ('Incomes' -> [ :movement | movement isIncome ]).
		  ('Expenses' -> [ :movement | movement isExpense ]).
		  ('Transfers' -> [ :movement | movement isTransfer ]) }
]

{ #category : 'updating' }
FSMovementsPage >> updateRows [
	"Show the movements every filter lets through; a filter being refilled has no choice for a moment"

	| conditions |
	(self filters allSatisfy: [ :each | self hasChoice: each ]) ifFalse: [ ^ self ].
	conditions := self filters collect: [ :each | (self choiceOf: each) value ].
	rows := finances movements reversed select: [ :movement | conditions allSatisfy: [ :each | each value: movement ] ].
	list dataAccessor removeAll.
	list dataAccessor addAll: rows.
	countLabel text: (self count: rows size of: 'movement').
	self refreshCards.
	self refreshCategoryChart
]
