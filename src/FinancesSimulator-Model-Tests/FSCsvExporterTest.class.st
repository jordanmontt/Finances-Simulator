"
I test the CSV export on an in-memory file system.
"
Class {
	#name : 'FSCsvExporterTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'finances'
	],
	#category : 'FinancesSimulator-Model-Tests-Persistence',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Persistence'
}

{ #category : 'helpers' }
FSCsvExporterTest >> linesOf: aFileName [

	^ (folder / aFileName) contents lines
]

{ #category : 'running' }
FSCsvExporterTest >> setUp [

	| bisa euros |
	super setUp.
	folder := FileSystem memory root / 'export'.
	finances := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	bisa := finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 2000)).
	euros := finances addAccount: (FSAccount named: 'Euros' openingBalance: (FSMoney eur: 1500.5s1)).
	finances addMovement: ((FSExpense
		  on: (Date year: 2026 month: 11 day: 1)
		  account: bisa
		  amount: (FSMoney bob: 45.5s1)
		  category: 'Food')
			 subcategory: 'Lunch';
			 note: 'Menu, "del dia"';
			 yourself).
	finances addMovement: (FSIncome
		 on: (Date year: 2026 month: 11 day: 30)
		 account: bisa
		 amount: (FSMoney bob: 138084)
		 category: 'Salary').
	finances addMovement: (FSTransfer
		 on: (Date year: 2026 month: 12 day: 2)
		 from: euros
		 to: bisa
		 amountOut: (FSMoney eur: 100)
		 amountIn: (FSMoney bob: 1150.7s1)).
	finances addConversion: (FSBankConversion
		 on: (Date year: 2026 month: 11 day: 30)
		 foreignAmount: (FSMoney eur: 12000)
		 officialRate: 13.01027s5
		 bankRate: 11.507s3
		 total: (FSMoney bob: 138084)
		 discounts: (FSMoney bob: 0)).
	finances addRate: (FSRate
		 on: (Date year: 2026 month: 11 day: 30)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.7s2).
	finances addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 2 day: 28) amount: (FSMoney eur: 9500) invoiced: true).
	(FSCsvExporter on: finances) exportTo: folder
]

{ #category : 'tests' }
FSCsvExporterTest >> testAccounts [

	self assert: (self linesOf: 'accounts.csv') equals: #( 'name,currency,opening_balance' 'BISA,BOB,2000.00' 'Euros,EUR,1500.50' )
]

{ #category : 'tests' }
FSCsvExporterTest >> testConversionsIncludeTheBankCut [

	self
		assert: (self linesOf: 'conversions.csv')
		equals: #( 'date,currency,foreign_amount,official_rate,bank_rate,total_bob,discounts_bob,bank_cut_bob,bank_cut_percent'
			   '2026-11-30,EUR,12000.00,13.01027,11.507,138084.00,0.00,18039.24,11.55' )
]

{ #category : 'tests' }
FSCsvExporterTest >> testEveryKindHasItsFile [

	self
		assert: (folder children collect: [ :each | each basename ]) asSet
		equals: #( 'accounts.csv' 'movements.csv' 'conversions.csv' 'rates.csv' 'planned-payments.csv' ) asSet
]

{ #category : 'tests' }
FSCsvExporterTest >> testExportingAgainReplacesTheFiles [

	(FSCsvExporter on: finances) exportTo: folder.
	self assert: (self linesOf: 'rates.csv') size equals: 2
]

{ #category : 'tests' }
FSCsvExporterTest >> testMovementsFollowMoneyManagerColumnsAndQuoteWhenNeeded [

	self
		assert: (self linesOf: 'movements.csv')
		equals: #( 'date,type,account,category,subcategory,note,amount,currency,to_account,amount_in,currency_in'
			   '2026-11-01,Expense,BISA,Food,Lunch,"Menu, ""del dia""",45.50,BOB,,,'
			   '2026-11-30,Income,BISA,Salary,,,138084.00,BOB,,,' '2026-12-02,Transfer,Euros,,,,100.00,EUR,BISA,1150.70,BOB' )
]

{ #category : 'tests' }
FSCsvExporterTest >> testPlannedPayments [

	self assert: (self linesOf: 'planned-payments.csv') equals: #( 'date,amount,currency,invoiced' '2027-02-28,9500.00,EUR,true' )
]

{ #category : 'tests' }
FSCsvExporterTest >> testRates [

	self assert: (self linesOf: 'rates.csv') equals: #( 'date,from,to,value' '2026-11-30,USD,BOB,11.70' )
]
