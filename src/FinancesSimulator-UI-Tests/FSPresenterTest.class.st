"
I hold the data the presenter tests show: the first contract payment, spending from October 2026 to January 2027, the official dollar rate and the payments still expected. Today is 15 January 2027. My subclasses test one presenter each, without opening windows.
"
Class {
	#name : 'FSPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'finances',
		'bisa',
		'euros',
		'application'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'testing' }
FSPresenterTest class >> isAbstract [

	^ self == FSPresenterTest
]

{ #category : 'helpers' }
FSPresenterTest >> presenterOn: aPresenterClass [

	^ aPresenterClass newApplication: application model: finances
]

{ #category : 'running' }
FSPresenterTest >> setUp [

	super setUp.
	application := FSApplication onFolder: FileSystem memory root / 'data'.
	finances := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	bisa := finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 2000)).
	euros := finances addAccount: (FSAccount named: 'Euros' openingBalance: (FSMoney eur: 1500)).
	self spend: 2500 in: 'Rent' on: (Date year: 2026 month: 10 day: 1).
	self spend: 1000 in: 'Food' on: (Date year: 2026 month: 10 day: 20).
	finances addMovement: (FSIncome
		 on: (Date year: 2026 month: 11 day: 30)
		 account: bisa
		 amount: (FSMoney bob: 138084)
		 category: 'Salary').
	finances addConversion: (FSBankConversion
		 on: (Date year: 2026 month: 11 day: 30)
		 foreignAmount: (FSMoney eur: 12000)
		 officialRate: 13.01027s5
		 bankRate: 11.507s3
		 total: (FSMoney bob: 138084)
		 discounts: (FSMoney bob: 0)).
	self spend: 2000 in: 'Rent' on: (Date year: 2026 month: 11 day: 1).
	self spend: 1500 in: 'Food' on: (Date year: 2026 month: 11 day: 15).
	self spend: 2000 in: 'Rent' on: (Date year: 2026 month: 12 day: 1).
	self spend: 2400 in: 'Food' on: (Date year: 2026 month: 12 day: 15).
	self spend: 200 in: 'Food' on: (Date year: 2027 month: 1 day: 5).
	finances addRate: (FSRate
		 on: (Date year: 2026 month: 11 day: 30)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.70s2).
	finances
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 2 day: 28) amount: (FSMoney eur: 9500) invoiced: true);
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 6 day: 30) amount: (FSMoney eur: 9500) invoiced: true);
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 10 day: 15) amount: (FSMoney eur: 9000) invoiced: true)
]

{ #category : 'helpers' }
FSPresenterTest >> spend: aNumber in: aCategory on: aDate [

	finances addMovement: (FSExpense
		 on: aDate
		 account: bisa
		 amount: (FSMoney bob: aNumber)
		 category: aCategory)
]
