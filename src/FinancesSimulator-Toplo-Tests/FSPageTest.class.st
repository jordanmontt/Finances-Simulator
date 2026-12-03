"
I give the tests of the pages the finances of someone who arrived in October 2026, on 15 January 2027: rent and food every month, a salary paid in euros and changed by the bank in November, a dollar rate and three contract payments still to come.
"
Class {
	#name : 'FSPageTest',
	#superclass : 'TestCase',
	#instVars : [
		'finances',
		'bisa',
		'euros',
		'space'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'testing' }
FSPageTest class >> isAbstract [

	^ self == FSPageTest
]

{ #category : 'running' }
FSPageTest >> closeWindowOf: aPage [
	"The page stops in the window's own process, as in the app: stopped from the test's process, it could change its selects while the window draws them"

	self inWindow: [ aPage stopListening ].
	space close
]

{ #category : 'running' }
FSPageTest >> dollarsOnly [
	"Finances in dollars with no rate to bolivianos"

	| dollars |
	dollars := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	dollars addAccount: (FSAccount named: 'Dollars' openingBalance: (FSMoney usd: 100)).
	^ dollars
]

{ #category : 'running' }
FSPageTest >> earn: aNumber on: aDate [

	finances addMovement: (FSIncome
		 on: aDate
		 account: bisa
		 amount: (FSMoney bob: aNumber)
		 category: 'Salary')
]

{ #category : 'running' }
FSPageTest >> inWindow: aBlock [
	"Do what aBlock does as the user would: in the window's own process, which draws it, and wait until the window has settled. Done from the test's process, it would race with the drawing"

	space deferAndSettle: aBlock
]

{ #category : 'running' }
FSPageTest >> setUp [

	super setUp.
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

{ #category : 'running' }
FSPageTest >> showInWindow: aPage [
	"In a window without a screen: Toplo runs a button's action only once the button is in a window"

	space := BlSpace new
		         host: BlHeadlessHost default;
		         extent: 1240 @ 860;
		         toTheme: FSTheme new;
		         yourself.
	space root addChild: aPage.
	space
		show;
		settle
]

{ #category : 'running' }
FSPageTest >> spend: aNumber in: aCategory on: aDate [

	finances addMovement: (FSExpense
		 on: aDate
		 account: bisa
		 amount: (FSMoney bob: aNumber)
		 category: aCategory)
]

{ #category : 'running' }
FSPageTest >> spendingInEurosOnly [
	"Finances that spend euros with no rate to bolivianos, as right after the first import"

	| spending cash |
	spending := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	cash := spending addAccount: (FSAccount named: 'Cash' openingBalance: (FSMoney eur: 100)).
	spending addMovement: (FSExpense
		 on: (Date year: 2026 month: 12 day: 3)
		 account: cash
		 amount: (FSMoney eur: 5)
		 category: 'Food').
	spending addMovement: (FSIncome
		 on: (Date year: 2026 month: 12 day: 1)
		 account: cash
		 amount: (FSMoney eur: 50)
		 category: 'Salary').
	spending addMovement: (FSTransfer
		 on: (Date year: 2026 month: 12 day: 2)
		 from: cash
		 to: cash
		 amount: (FSMoney eur: 1)).
	^ spending
]
