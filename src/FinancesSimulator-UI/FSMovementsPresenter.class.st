"
I am the Movements page: the movements imported from Money Manager, newest first, filtered by month, type and category.

Each filter offers label -> condition pairs, the first one letting everything through.
"
Class {
	#name : 'FSMovementsPresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'monthFilter',
		'typeFilter',
		'categoryFilter',
		'table',
		'footerLabel'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'accessing' }
FSMovementsPresenter >> amountColorOf: aMovement [

	aMovement isTransfer ifTrue: [ ^ self theme ghostTextColor ].
	aMovement isIncome ifTrue: [ ^ self theme successTextColor ].
	^ self theme textColor
]

{ #category : 'accessing' }
FSMovementsPresenter >> categoryFilterNames [

	^ categoryFilter items collect: [ :each | each key ] as: Array
]

{ #category : 'accessing' }
FSMovementsPresenter >> categoryOf: aMovement [

	aMovement subcategory isEmpty ifTrue: [ ^ aMovement category ].
	^ aMovement category , ' · ' , aMovement subcategory
]

{ #category : 'options' }
FSMovementsPresenter >> categoryOptions [

	| categories |
	categories := ((finances movements reject: [ :each | each isTransfer ]) collect: [ :each | each category ]) asSet asArray sort.
	^ { ('All categories' -> [ :movement | true ]) }
	  ,
	  (categories collect: [ :category | category -> [ :movement | movement isTransfer not and: [ movement category = category ] ] ])
]

{ #category : 'accessing' }
FSMovementsPresenter >> cellsOf: aMovement [

	aMovement isTransfer ifTrue: [
		^ {
			  (self dayNameOf: aMovement date).
			  (aMovement fromAccount name , ' → ' , aMovement toAccount name).
			  aMovement typeName.
			  (self transferAmountOf: aMovement).
			  aMovement note } ].
	^ {
		  (self dayNameOf: aMovement date).
		  aMovement account name.
		  (self categoryOf: aMovement).
		  (self signedAmountOf: aMovement).
		  aMovement note }
]

{ #category : 'initialization' }
FSMovementsPresenter >> columnTitled: aTitle at: anIndex [

	^ self column: aTitle evaluated: [ :each | (self cellsOf: each) at: anIndex ]
]

{ #category : 'accessing' }
FSMovementsPresenter >> columnTitles [

	^ table columns collect: [ :each | each title ] as: Array
]

{ #category : 'initialization' }
FSMovementsPresenter >> connectPresenters [

	{
		monthFilter.
		typeFilter.
		categoryFilter } do: [ :each | each whenSelectedItemChangedDo: [ self updateRows ] ].
	super connectPresenters
]

{ #category : 'layout' }
FSMovementsPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 12;
		  spacing: 8;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 8;
			   add: monthFilter width: 220;
			   add: typeFilter width: 160;
			   add: categoryFilter width: 220;
			   yourself)
		  expand: false;
		  add: table;
		  add: footerLabel expand: false;
		  yourself
]

{ #category : 'descriptions' }
FSMovementsPresenter >> footerDescription [

	| rows |
	rows := self rows.
	^ self describe: [
		  rows size printString , (rows size = 1
			   ifTrue: [ ' movement' ]
			   ifFalse: [ ' movements' ]) , ' · income ' , (finances bolivianosOf: (rows select: [ :each | each isIncome ])) printString
		  , ' · expenses ' , (finances bolivianosOf: (rows select: [ :each | each isExpense ])) printString ]
]

{ #category : 'accessing' }
FSMovementsPresenter >> footerText [

	^ footerLabel label
]

{ #category : 'initialization' }
FSMovementsPresenter >> initializePresenters [
	"The note comes last, so that the scroll bar never hides the end of an amount"

	monthFilter := self newDropList display: [ :each | each key ].
	typeFilter := self newDropList
		              display: [ :each | each key ];
		              items: self typeOptions;
		              yourself.
	categoryFilter := self newDropList display: [ :each | each key ].
	table := self newTable.
	table
		addColumn: ((self columnTitled: 'Date' at: 1) width: 100);
		addColumn: ((self columnTitled: 'Account' at: 2) width: 130);
		addColumn: ((self columnTitled: 'Category' at: 3) width: 190);
		addColumn: ((self columnTitled: 'Amount' at: 4)
			 width: 190;
			 displayAlignment: [ :each | SpColumnAlignment right ];
			 displayColor: [ :each | self amountColorOf: each ];
			 yourself);
		addColumn: (self columnTitled: 'Note' at: 5).
	footerLabel := self newLabel
		               addStyle: 'fsDetail';
		               yourself
]

{ #category : 'accessing' }
FSMovementsPresenter >> monthFilterNames [

	^ monthFilter items collect: [ :each | each key ] as: Array
]

{ #category : 'options' }
FSMovementsPresenter >> monthOptions [

	^ { ('All months' -> [ :movement | true ]) }
	  , (finances months reversed collect: [ :month | (self monthNameOf: month) -> [ :movement | movement month = month ] ])
]

{ #category : 'updating' }
FSMovementsPresenter >> refill: aDropList with: someOptions [
	"Keep the option with the same label selected, when there still is one"

	| previous |
	previous := aDropList selectedItem.
	aDropList items: someOptions.
	previous ifNil: [ ^ aDropList selectIndex: 1 ].
	aDropList selectItem: (someOptions detect: [ :each | each key = previous key ] ifNone: [ someOptions first ])
]

{ #category : 'updating' }
FSMovementsPresenter >> refresh [

	self refill: monthFilter with: self monthOptions.
	self refill: categoryFilter with: self categoryOptions.
	self updateRows
]

{ #category : 'accessing' }
FSMovementsPresenter >> rows [

	^ table items
]

{ #category : 'selecting' }
FSMovementsPresenter >> select: aName in: aDropList [

	aDropList selectItem: (aDropList items detect: [ :each | each key = aName ])
]

{ #category : 'selecting' }
FSMovementsPresenter >> selectCategoryNamed: aString [

	self select: aString in: categoryFilter
]

{ #category : 'selecting' }
FSMovementsPresenter >> selectMonthNamed: aString [

	self select: aString in: monthFilter
]

{ #category : 'selecting' }
FSMovementsPresenter >> selectTypeNamed: aString [

	self select: aString in: typeFilter
]

{ #category : 'accessing' }
FSMovementsPresenter >> signedAmountOf: aMovement [

	| amount |
	amount := aMovement signedAmount.
	amount isPositive ifTrue: [ ^ '+' , amount printString ].
	^ amount printString
]

{ #category : 'accessing' }
FSMovementsPresenter >> sortableColumnTitles [

	^ (table columns select: [ :each | each isSortable ]) collect: [ :each | each title ] as: Array
]

{ #category : 'accessing' }
FSMovementsPresenter >> transferAmountOf: aTransfer [

	aTransfer amountOut = aTransfer amountIn ifTrue: [ ^ aTransfer amountOut printString ].
	^ aTransfer amountOut printString , ' → ' , aTransfer amountIn printString
]

{ #category : 'options' }
FSMovementsPresenter >> typeOptions [

	^ {
		  ('All types' -> [ :movement | true ]).
		  ('Incomes' -> [ :movement | movement isIncome ]).
		  ('Expenses' -> [ :movement | movement isExpense ]).
		  ('Transfers' -> [ :movement | movement isTransfer ]) }
]

{ #category : 'updating' }
FSMovementsPresenter >> updateRows [

	| filters |
	filters := {
		           monthFilter.
		           typeFilter.
		           categoryFilter } collect: [ :each | each selectedItem ].
	(filters includes: nil) ifTrue: [ ^ self ].
	table items: (finances movements reversed select: [ :movement | filters allSatisfy: [ :each | each value value: movement ] ]).
	footerLabel label: self footerDescription
]
