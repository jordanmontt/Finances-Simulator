"
I am a backup of Money Manager (an .mmbak file, an SQLite database), read once: its accounts with their currencies, and its movements, which I turn into FSIncome, FSExpense and FSTransfer on the app's accounts.

How Money Manager keeps them (INOUTCOME): DO_TYPE 0 is an income, 1 an expense, 3 and 4 the two halves of a transfer (out of and into their own account, sharing txUidTrans), 7 a 'modify balance' that raises an account to what it holds. AMOUNT_ACCOUNT is the amount in the account's currency; WDATE the date the user sees; ZCONTENT the note. A category with a parent (pUid) is a subcategory of it. Deleted rows have IS_DEL = 1.

Read one with: FSMoneyManagerBackup readFile: aFileReference.
"
Class {
	#name : 'FSMoneyManagerBackup',
	#superclass : 'Object',
	#instVars : [
		'accountRows',
		'currencies',
		'categoryRows',
		'movementRows'
	],
	#category : 'FinancesSimulator-Model-Input',
	#package : 'FinancesSimulator-Model',
	#tag : 'Input'
}

{ #category : 'instance creation' }
FSMoneyManagerBackup class >> readConnection: anSQLite3Connection [

	^ self new readConnection: anSQLite3Connection
]

{ #category : 'instance creation' }
FSMoneyManagerBackup class >> readFile: aFileReference [

	| connection |
	connection := SQLite3Connection openOn: aFileReference fullName.
	^ [ self readConnection: connection ] ensure: [ connection close ]
]

{ #category : 'accessing' }
FSMoneyManagerBackup >> accountNames [

	^ accountRows collect: [ :row | self nameOfAccountRow: row ]
]

{ #category : 'private' }
FSMoneyManagerBackup >> accountOf: aRow on: accountsByName [

	^ accountsByName at: (self nameOfAccountRow: (accountRows detect: [ :each | (each at: 'uid') = (aRow at: 'assetUid') ]))
]

{ #category : 'private' }
FSMoneyManagerBackup >> amountOf: aRow in: anAccount [
	"AMOUNT_ACCOUNT is in the account's currency, a Float that holds cents: 21.08 is 2107.9999... cents"

	^ FSMoney amount: (((aRow at: 'AMOUNT_ACCOUNT') * 100) rounded / 100 asScaledDecimal: 2) currency: anAccount currency
]

{ #category : 'private' }
FSMoneyManagerBackup >> balanceAdjustmentOf: aRow on: accountsByName [
	"Money Manager's 'modify balance' raises an account to what it holds: money it had but no movement explains"

	| account |
	account := self accountOf: aRow on: accountsByName.
	^ (FSIncome
		   on: (self dateOf: aRow)
		   account: account
		   amount: (self amountOf: aRow in: account)
		   category: 'Balance adjustment')
		  note: (aRow at: 'ZCONTENT');
		  yourself
]

{ #category : 'private' }
FSMoneyManagerBackup >> categorized: aClass of: aRow on: accountsByName [
	"A category with a parent is a subcategory of it"

	| account category names movement |
	account := self accountOf: aRow on: accountsByName.
	category := categoryRows at: (aRow at: 'ctgUid').
	names := categoryRows
		         at: (category at: 'pUid')
		         ifPresent: [ :parent |
			         {
				         (parent at: 'NAME').
				         (category at: 'NAME') } ]
		         ifAbsent: [
			         {
				         (category at: 'NAME').
				         '' } ].
	movement := aClass
		            on: (self dateOf: aRow)
		            account: account
		            amount: (self amountOf: aRow in: account)
		            category: names first.
	movement
		subcategory: names second;
		note: (aRow at: 'ZCONTENT').
	^ movement
]

{ #category : 'accessing' }
FSMoneyManagerBackup >> currencyOfAccountNamed: aString [

	^ currencies at: ((accountRows detect: [ :row | (self nameOfAccountRow: row) = aString ]) at: 'currencyUid')
]

{ #category : 'private' }
FSMoneyManagerBackup >> dateOf: aRow [
	"WDATE is the date the user sees, as 2026-11-30"

	^ Date readFrom: (aRow at: 'WDATE') pattern: 'yyyy-mm-dd'
]

{ #category : 'private' }
FSMoneyManagerBackup >> movementOf: aRow on: accountsByName transfersIn: transfersIn [

	| type |
	type := aRow at: 'DO_TYPE'.
	type = '0' ifTrue: [ ^ self categorized: FSIncome of: aRow on: accountsByName ].
	type = '1' ifTrue: [ ^ self categorized: FSExpense of: aRow on: accountsByName ].
	type = '3' ifTrue: [ ^ self transferOf: aRow into: (transfersIn at: (aRow at: 'txUidTrans')) on: accountsByName ].
	type = '7' ifTrue: [ ^ self balanceAdjustmentOf: aRow on: accountsByName ].
	^ FSInvalidInput signal:
		  'A movement of ' , (aRow at: 'WDATE') , ' is of a kind of Money Manager the import does not know (' , type , ')'
]

{ #category : 'movements' }
FSMoneyManagerBackup >> movementsOn: accountsByName [
	"Answer my movements, oldest first, on the accounts of accountsByName, the app's account for each of my account names. A transfer is one movement made of its two rows"

	| transfersIn |
	transfersIn := Dictionary new.
	movementRows do: [ :row | (row at: 'DO_TYPE') = '4' ifTrue: [ transfersIn at: (row at: 'txUidTrans') put: row ] ].
	^ (movementRows reject: [ :row | (row at: 'DO_TYPE') = '4' ]) collect: [ :row |
		  self movementOf: row on: accountsByName transfersIn: transfersIn ]
]

{ #category : 'private' }
FSMoneyManagerBackup >> nameOfAccountRow: aRow [
	"Money Manager may keep spaces around a name, as in 'Cash '"

	^ (aRow at: 'NIC_NAME') trimBoth
]

{ #category : 'initialization' }
FSMoneyManagerBackup >> readConnection: anSQLite3Connection [
	"Read everything at once, so the file can be closed. ZDATE, when the movement was typed, is milliseconds as text"

	currencies := Dictionary new.
	(anSQLite3Connection execute: 'SELECT uid, ISO FROM CURRENCY') rows do: [ :row |
		currencies at: (row at: 'uid') put: (FSCurrency fromCode: (row at: 'ISO')) ].
	accountRows := (anSQLite3Connection execute: 'SELECT uid, NIC_NAME, currencyUid FROM ASSETS ORDER BY ORDERSEQ') rows.
	categoryRows := Dictionary new.
	(anSQLite3Connection execute: 'SELECT uid, NAME, pUid FROM ZCATEGORY') rows do: [ :row |
		categoryRows at: (row at: 'uid') put: row ].
	movementRows := (anSQLite3Connection execute:
		                 'SELECT assetUid, ctgUid, ZCONTENT, WDATE, DO_TYPE, AMOUNT_ACCOUNT, txUidTrans FROM INOUTCOME WHERE IS_DEL = 0 ORDER BY WDATE, CAST(ZDATE AS INTEGER)')
		                rows
]

{ #category : 'private' }
FSMoneyManagerBackup >> transferOf: anOutRow into: anInRow on: accountsByName [

	| from to |
	from := self accountOf: anOutRow on: accountsByName.
	to := self accountOf: anInRow on: accountsByName.
	^ (FSTransfer
		   on: (self dateOf: anOutRow)
		   from: from
		   to: to
		   amountOut: (self amountOf: anOutRow in: from)
		   amountIn: (self amountOf: anInRow in: to))
		  note: (anOutRow at: 'ZCONTENT');
		  yourself
]
