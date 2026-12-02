"
I export all the data of an FSFinances as CSV files, one per kind: accounts, movements, bank conversions, rates and planned payments. Files are UTF-8, with ISO dates and a dot as decimal separator, so spreadsheets open them as they are.

Pharo 15 has no CSV library (NeoCSV is not in the image), so I quote fields myself.
"
Class {
	#name : 'FSCsvExporter',
	#superclass : 'Object',
	#instVars : [
		'finances'
	],
	#category : 'FinancesSimulator-Model-Persistence',
	#package : 'FinancesSimulator-Model',
	#tag : 'Persistence'
}

{ #category : 'instance creation' }
FSCsvExporter class >> on: aFinances [

	^ self new setFinances: aFinances
]

{ #category : 'formatting' }
FSCsvExporter >> amountOf: aMoney [

	^ aMoney amount printShowingDecimalPlaces: 2
]

{ #category : 'rows' }
FSCsvExporter >> categorizedFieldsOf: aMovement [

	^ {
		  (self dateOf: aMovement date).
		  aMovement typeName.
		  aMovement account name.
		  aMovement category.
		  aMovement subcategory.
		  aMovement note.
		  (self amountOf: aMovement amount).
		  aMovement amount currency code asString.
		  ''.
		  ''.
		  '' }
]

{ #category : 'rows' }
FSCsvExporter >> conversionFieldsOf: aConversion [

	^ {
		  (self dateOf: aConversion date).
		  aConversion currency code asString.
		  (self amountOf: aConversion foreignAmount).
		  (self rateOf: aConversion officialRate).
		  (self rateOf: aConversion bankRate).
		  (self amountOf: aConversion total).
		  (self amountOf: aConversion discounts).
		  (self amountOf: aConversion bankCut).
		  (aConversion bankCutRatio * 100 printShowingDecimalPlaces: 2) }
]

{ #category : 'formatting' }
FSCsvExporter >> dateOf: aDate [

	^ aDate yyyymmdd
]

{ #category : 'exporting' }
FSCsvExporter >> exportTo: aFolder [

	aFolder ensureCreateDirectory.
	self
		write: 'accounts.csv'
		header: #( 'name' 'currency' 'opening_balance' )
		rows: (finances accounts collect: [ :each |
			 {
				 each name.
				 each currency code asString.
				 (self amountOf: each openingBalance) } ])
		in: aFolder.
	self
		write: 'movements.csv'
		header: #( 'date' 'type' 'account' 'category' 'subcategory' 'note' 'amount' 'currency' 'to_account' 'amount_in' 'currency_in' )
		rows: (finances movements collect: [ :each | each csvFieldsWith: self ])
		in: aFolder.
	self
		write: 'conversions.csv'
		header:
		#( 'date' 'currency' 'foreign_amount' 'official_rate' 'bank_rate' 'total_bob' 'discounts_bob' 'bank_cut_bob' 'bank_cut_percent' )
		rows: (finances conversions collect: [ :each | self conversionFieldsOf: each ])
		in: aFolder.
	self
		write: 'rates.csv'
		header: #( 'date' 'from' 'to' 'value' )
		rows: (finances rates collect: [ :each |
			 {
				 (self dateOf: each date).
				 each from code asString.
				 each to code asString.
				 (self rateOf: each value) } ])
		in: aFolder.
	self
		write: 'planned-payments.csv'
		header: #( 'date' 'amount' 'currency' 'invoiced' )
		rows: (finances plannedPayments collect: [ :each |
			 {
				 (self dateOf: each date).
				 (self amountOf: each amount).
				 each currency code asString.
				 each isInvoiced printString } ])
		in: aFolder
]

{ #category : 'writing' }
FSCsvExporter >> quoted: aString [

	(aString includesAny: {
		 $,.
		 $".
		 Character cr.
		 Character lf }) ifFalse: [ ^ aString ].
	^ '"' , (aString copyReplaceAll: '"' with: '""') , '"'
]

{ #category : 'formatting' }
FSCsvExporter >> rateOf: aNumber [
	"Keep the decimals the rate was typed with"

	aNumber isInteger ifTrue: [ ^ aNumber printString ].
	aNumber class = ScaledDecimal ifTrue: [ ^ aNumber printShowingDecimalPlaces: aNumber scale ].
	^ aNumber printShowingDecimalPlaces: 6
]

{ #category : 'initialization' }
FSCsvExporter >> setFinances: aFinances [

	finances := aFinances
]

{ #category : 'rows' }
FSCsvExporter >> transferFieldsOf: aTransfer [

	^ {
		  (self dateOf: aTransfer date).
		  aTransfer typeName.
		  aTransfer fromAccount name.
		  ''.
		  ''.
		  aTransfer note.
		  (self amountOf: aTransfer amountOut).
		  aTransfer amountOut currency code asString.
		  aTransfer toAccount name.
		  (self amountOf: aTransfer amountIn).
		  aTransfer amountIn currency code asString }
]

{ #category : 'writing' }
FSCsvExporter >> write: aFileName header: aHeader rows: someRows in: aFolder [

	| file |
	file := aFolder / aFileName.
	file ensureDelete.
	file writeStreamDo: [ :stream |
		self writeLine: aHeader on: stream.
		someRows do: [ :each | self writeLine: each on: stream ] ]
]

{ #category : 'writing' }
FSCsvExporter >> writeLine: someFields on: aStream [

	someFields do: [ :each | aStream nextPutAll: (self quoted: each) ] separatedBy: [ aStream nextPut: $, ].
	aStream nextPut: Character lf
]
