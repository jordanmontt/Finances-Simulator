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
FSMovementsPresenter >> categoryFilterNames [

	^ categoryFilter items collect: [ :each | each key ] as: Array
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
			  aMovement date yyyymmdd.
			  aMovement typeName.
			  (aMovement fromAccount name , ' → ' , aMovement toAccount name).
			  ''.
			  ''.
			  aMovement note.
			  (aMovement amountOut printString , ' → ' , aMovement amountIn printString) } ].
	^ {
		  aMovement date yyyymmdd.
		  aMovement typeName.
		  aMovement account name.
		  aMovement category.
		  aMovement subcategory.
		  aMovement note.
		  aMovement amount printString }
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
			   add: monthFilter;
			   add: typeFilter;
			   add: categoryFilter;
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

	monthFilter := self newDropList display: [ :each | each key ].
	typeFilter := self newDropList
		              display: [ :each | each key ];
		              items: self typeOptions;
		              yourself.
	categoryFilter := self newDropList display: [ :each | each key ].
	table := self newTable.
	#( 'Date' 'Type' 'Account' 'Category' 'Subcategory' 'Note' 'Amount' ) withIndexDo: [ :title :index |
		table addColumn: (SpStringTableColumn title: title evaluated: [ :each | (self cellsOf: each) at: index ]) ].
	footerLabel := self newLabel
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
