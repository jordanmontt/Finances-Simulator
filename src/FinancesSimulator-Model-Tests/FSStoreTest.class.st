"
I test FSStore on an in-memory file system.
"
Class {
	#name : 'FSStoreTest',
	#superclass : 'TestCase',
	#instVars : [
		'store',
		'folder'
	],
	#category : 'FinancesSimulator-Model-Tests-Persistence',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Persistence'
}

{ #category : 'helpers' }
FSStoreTest >> sampleFinances [

	| finances bisa |
	finances := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	bisa := finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 2000)).
	finances addMovement: ((FSExpense
		  on: (Date year: 2026 month: 11 day: 1)
		  account: bisa
		  amount: (FSMoney bob: 45.50s2)
		  category: 'Food')
			 subcategory: 'Lunch';
			 yourself).
	finances addConversion: (FSBankConversion
		 on: (Date year: 2026 month: 11 day: 30)
		 foreignAmount: (FSMoney eur: 12000)
		 officialRate: 13.01027s5
		 bankRate: 11.507s3
		 total: (FSMoney bob: 138084.00s2)
		 discounts: (FSMoney bob: 0)).
	finances addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 2 day: 28) amount: (FSMoney eur: 9500) invoiced: true).
	finances settings adaptationMonths: { (Month year: 2026 month: 10) }.
	^ finances
]

{ #category : 'running' }
FSStoreTest >> setUp [

	super setUp.
	folder := FileSystem memory root / 'FinancesSimulator-data'.
	store := FSStore inFolder: folder
]

{ #category : 'tests' }
FSStoreTest >> testFollowedFinancesAreSavedAfterEveryChange [

	| finances |
	finances := self sampleFinances.
	store follow: finances.
	finances addRate: (FSRate
		 on: (Date year: 2026 month: 11 day: 30)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.7s1).
	self assert: store load rates size equals: 1.
	store stopFollowing: finances.
	finances removeRate: finances rates first.
	self assert: store load rates size equals: 1
]

{ #category : 'tests' }
FSStoreTest >> testLoadedFinancesStillAnnounceChanges [

	| loaded count |
	store save: self sampleFinances.
	loaded := store load.
	count := 0.
	loaded whenChangedDo: [ count := count + 1 ] for: self.
	loaded addRate: (FSRate
		 on: (Date year: 2026 month: 11 day: 30)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.7s1).
	self assert: count equals: 1
]

{ #category : 'tests' }
FSStoreTest >> testLoadedFinancesTakeReferenceRates [

	| saved loaded |
	saved := self sampleFinances.
	saved referenceRates: { (FSRate
		 referenceOn: (Date year: 2027 month: 1 day: 14)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 12) }.
	store save: saved.
	self deny: ((folder / 'data.ston') contents includesSubstring: 'referenceRates').
	loaded := store load.
	self assert: (loaded netWorthIn: FSCurrency bob) equals: (FSMoney bob: 1954.50s2).
	loaded referenceRates: { (FSRate
		 referenceOn: (Date year: 2027 month: 1 day: 14)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 12) }.
	self assert: (loaded netWorthIn: FSCurrency usd) equals: (FSMoney usd: 1954.50s2 / 12)
]

{ #category : 'tests' }
FSStoreTest >> testLoadingWithoutAFileGivesEmptyFinances [

	| finances |
	finances := store load.
	self assert: finances accounts isEmpty.
	self assert: finances movements isEmpty
]

{ #category : 'tests' }
FSStoreTest >> testSavedFinancesLoadBackTheSame [

	| saved loaded account |
	saved := self sampleFinances.
	store save: saved.
	self assert: (folder / 'data.ston') exists.
	loaded := store load.
	account := loaded accounts first.
	self assert: account name equals: 'BISA'.
	self assert: loaded movements first account identicalTo: account.
	self assert: loaded movements first subcategory equals: 'Lunch'.
	self assert: loaded movements first amount equals: (FSMoney bob: 45.50s2).
	self assert: loaded conversions first bankCut equals: (FSMoney bob: 18039.24s2).
	self assert: loaded plannedPayments first isInvoiced.
	self assert: (loaded settings isAdaptation: (Month year: 2026 month: 10)).
	self assert: (loaded balanceOf: account on: (Date year: 2027 month: 1 day: 1)) equals: (FSMoney bob: 1954.50s2)
]

{ #category : 'tests' }
FSStoreTest >> testTheClockAndSubscriptionsAreNotSaved [

	| contents |
	store save: self sampleFinances.
	contents := (folder / 'data.ston') contents.
	self deny: (contents includesSubstring: 'clock').
	self deny: (contents includesSubstring: 'announcer').
	self assert: (contents includesSubstring: 'settings')
]
