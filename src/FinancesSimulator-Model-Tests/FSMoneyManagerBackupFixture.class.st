"
I build a small Money Manager backup for tests: an SQLite database with the tables and columns the import reads, typed as Money Manager types them (DO_TYPE and WDATE are text, AMOUNT_ACCOUNT is real). Accounts and categories use their name as their uid.

In memory: FSMoneyManagerBackupFixture new. In a file, to read it as the app does: FSMoneyManagerBackupFixture inFile: aFileReference. Close me when done.
"
Class {
	#name : 'FSMoneyManagerBackupFixture',
	#superclass : 'Object',
	#instVars : [
		'connection',
		'rowCount'
	],
	#category : 'FinancesSimulator-Model-Tests-Support',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
FSMoneyManagerBackupFixture class >> inFile: aFileReference [

	^ self basicNew setConnection: (SQLite3Connection openOn: aFileReference fullName)
]

{ #category : 'instance creation' }
FSMoneyManagerBackupFixture class >> new [

	^ self basicNew setConnection: (SQLite3Connection openOn: ':memory:')
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addAccount: aName currency: aCode [
	"Money Manager may keep spaces around a name, as in 'Cash '"

	connection execute: 'INSERT INTO ASSETS VALUES (?, ?, ?, (SELECT count(*) + 1 FROM ASSETS))' with: {
		aName.
		aName.
		('BOB_' , aCode) }
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addBalanceAdjustmentOn: aDateString account: anAccountName amount: aFloat [
	"Money Manager's 'modify balance': type 7, in the category -4"

	self
		addRow: 7
		on: aDateString
		account: anAccountName
		toAccount: ''
		amount: aFloat
		category: '-4'
		note: 'Recount'
		transfer: ''
		deleted: false
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addCategory: aName [
	"Money Manager gives a category without a parent the parent '0', or none"

	connection execute: 'INSERT INTO ZCATEGORY VALUES (?, ?, 1, ''0'')' with: {
		aName.
		aName }
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addDeletedExpenseOn: aDateString account: anAccountName amount: aFloat category: aCategoryName [

	self
		addRow: 1
		on: aDateString
		account: anAccountName
		toAccount: ''
		amount: aFloat
		category: aCategoryName
		note: ''
		transfer: ''
		deleted: true
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addExpenseOn: aDateString account: anAccountName amount: aFloat category: aCategoryName note: aString [

	self
		addRow: 1
		on: aDateString
		account: anAccountName
		toAccount: ''
		amount: aFloat
		category: aCategoryName
		note: aString
		transfer: ''
		deleted: false
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addIncomeOn: aDateString account: anAccountName amount: aFloat category: aCategoryName note: aString [

	self
		addRow: 0
		on: aDateString
		account: anAccountName
		toAccount: ''
		amount: aFloat
		category: aCategoryName
		note: aString
		transfer: ''
		deleted: false
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addRow: aType on: aDateString account: anAccountName toAccount: anotherAccountName amount: aFloat category: aCategoryName note: aString transfer: aTransferUid deleted: aBoolean [
	"One row of INOUTCOME. ZDATE, the time it was typed, grows with each row"

	rowCount := rowCount + 1.
	connection execute: 'INSERT INTO INOUTCOME VALUES (?, ?, ?, ?, ?, '''', ?, ?, ?, ?, ?, ?)' with: {
		rowCount printString.
		anAccountName.
		anotherAccountName.
		aCategoryName.
		aString.
		aDateString.
		(1700000000000 + rowCount) printString.
		aType printString.
		aFloat.
		aTransferUid.
		(aBoolean
			 ifTrue: [ 1 ]
			 ifFalse: [ 0 ]) }
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addSubcategory: aName of: aCategoryName [

	connection execute: 'INSERT INTO ZCATEGORY VALUES (?, ?, 1, ?)' with: {
		aName.
		aName.
		aCategoryName }
]

{ #category : 'adding' }
FSMoneyManagerBackupFixture >> addTransferOn: aDateString from: anAccountName to: anotherAccountName out: aFloat in: anotherFloat note: aString [
	"Money Manager keeps a transfer as two rows sharing txUidTrans: type 3 takes the money out of its account, type 4 puts it into its own, each amount in its account's currency"

	| transferUid |
	transferUid := 'transfer-' , rowCount printString.
	self
		addRow: 3
		on: aDateString
		account: anAccountName
		toAccount: anotherAccountName
		amount: aFloat
		category: ''
		note: aString
		transfer: transferUid
		deleted: false.
	self
		addRow: 4
		on: aDateString
		account: anotherAccountName
		toAccount: anAccountName
		amount: anotherFloat
		category: ''
		note: aString
		transfer: transferUid
		deleted: false
]

{ #category : 'running' }
FSMoneyManagerBackupFixture >> close [

	connection close
]

{ #category : 'accessing' }
FSMoneyManagerBackupFixture >> connection [

	^ connection
]

{ #category : 'initialization' }
FSMoneyManagerBackupFixture >> setConnection: aConnection [

	connection := aConnection.
	rowCount := 0.
	connection execute: 'CREATE TABLE CURRENCY (uid varchar, ISO varchar)'.
	connection execute: 'INSERT INTO CURRENCY VALUES (''BOB_BOB'', ''BOB''), (''BOB_EUR'', ''EUR''), (''BOB_USD'', ''USD'')'.
	connection execute: 'CREATE TABLE ASSETS (uid TEXT, NIC_NAME varchar, currencyUid TEXT, ORDERSEQ INTEGER)'.
	connection execute: 'CREATE TABLE ZCATEGORY (uid TEXT, NAME varchar, TYPE INTEGER, pUid TEXT)'.
	connection execute:
		'CREATE TABLE INOUTCOME (uid TEXT, assetUid TEXT, toAssetUid TEXT, ctgUid TEXT, ZCONTENT VARCHAR, ZDATA VARCHAR, WDATE VARCHAR, ZDATE VARCHAR, DO_TYPE VARCHAR, AMOUNT_ACCOUNT REAL, txUidTrans TEXT, IS_DEL INTEGER)'
]
