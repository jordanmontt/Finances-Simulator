"
I tell the stories the app is for, through the public API of FSFinances only, with today fixed on 15 January 2027.

The data: the first payment of the contract (12,000 EUR bought by the bank at 11.507 while the official rate was 13.01027, paid as Bs 138,084 on 30 November 2026), October 2026 as an adaptation month, made-up spending for November to January, the official dollar at 11.70, and the 28,000 EUR still expected from the contract, all invoiced.
"
Class {
	#name : 'FSFirstContractYearAcceptanceTest',
	#superclass : 'TestCase',
	#instVars : [
		'finances',
		'bisa',
		'euros'
	],
	#category : 'FinancesSimulator-Model-AcceptanceTests',
	#package : 'FinancesSimulator-Model-AcceptanceTests'
}

{ #category : 'running' }
FSFirstContractYearAcceptanceTest >> planTheRestOfTheContract [

	finances
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 2 day: 28) amount: (FSMoney eur: 9500) invoiced: true);
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 6 day: 30) amount: (FSMoney eur: 9500) invoiced: true);
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 10 day: 15) amount: (FSMoney eur: 9000) invoiced: true)
]

{ #category : 'running' }
FSFirstContractYearAcceptanceTest >> receiveTheFirstPayment [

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
		 total: (FSMoney bob: 138084.00s2)
		 discounts: (FSMoney bob: 0))
]

{ #category : 'running' }
FSFirstContractYearAcceptanceTest >> setUp [

	super setUp.
	finances := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	bisa := finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 2000)).
	euros := finances addAccount: (FSAccount named: 'Euros' openingBalance: (FSMoney eur: 1500)).
	self spendInOctober.
	self receiveTheFirstPayment.
	self spendFromNovemberToJanuary.
	finances addRate: (FSRate
		 on: (Date year: 2026 month: 11 day: 30)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.70s2).
	self planTheRestOfTheContract
]

{ #category : 'running' }
FSFirstContractYearAcceptanceTest >> spend: aNumber in: aCategory on: aDate [

	finances addMovement: (FSExpense
		 on: aDate
		 account: bisa
		 amount: (FSMoney bob: aNumber)
		 category: aCategory)
]

{ #category : 'running' }
FSFirstContractYearAcceptanceTest >> spendFromNovemberToJanuary [

	self spend: 2000 in: 'Rent' on: (Date year: 2026 month: 11 day: 1).
	self spend: 1200 in: 'Food' on: (Date year: 2026 month: 11 day: 15).
	self spend: 300 in: 'Transport' on: (Date year: 2026 month: 11 day: 16).
	self spend: 2000 in: 'Rent' on: (Date year: 2026 month: 12 day: 1).
	self spend: 1400 in: 'Food' on: (Date year: 2026 month: 12 day: 15).
	self spend: 300 in: 'Transport' on: (Date year: 2026 month: 12 day: 16).
	self spend: 700 in: 'Gifts' on: (Date year: 2026 month: 12 day: 24).
	self spend: 200 in: 'Food' on: (Date year: 2027 month: 1 day: 5)
]

{ #category : 'running' }
FSFirstContractYearAcceptanceTest >> spendInOctober [

	self spend: 2500 in: 'Rent' on: (Date year: 2026 month: 10 day: 1).
	self spend: 3000 in: 'Furniture' on: (Date year: 2026 month: 10 day: 5).
	self spend: 1000 in: 'Food' on: (Date year: 2026 month: 10 day: 20)
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testANewMoneyManagerImportKeepsWhatITypedInTheApp [

	finances replaceMovements: { (FSIncome
		 on: (Date year: 2026 month: 11 day: 30)
		 account: bisa
		 amount: (FSMoney bob: 138084)
		 category: 'Salary') }.
	self assert: finances movements size equals: 1.
	self assert: finances conversions size equals: 1.
	self assert: finances plannedPayments size equals: 3.
	self assert: finances rates size equals: 1.
	self assert: finances unmatchedConversions isEmpty
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testHowMuchTheBankKeptOfMyFirstPayment [

	| conversion |
	conversion := finances conversions first.
	self assert: conversion bankCut equals: (FSMoney bob: 18039.24s2).
	self assert: (conversion bankCutRatio * 10000) rounded / 100 equals: 11.55s2.
	self assert: (finances bankCutIn: 2026) equals: (FSMoney bob: 18039.24s2).
	self assert: (finances bankCutIn: 2027) isZero.
	self assert: finances unmatchedConversions isEmpty
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testMyAverageSpendStartsAfterTheAdaptationMonth [

	self assert: finances averagedMonths asArray equals: {
		(Month year: 2026 month: 11).
		(Month year: 2026 month: 12) }.
	self assert: finances averageMonthlySpend equals: (FSMoneyBag with: (FSMoney bob: 3950))
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testMyEmergencyFundIsFull [
	"It covers what I spend in bolivianos; my euros count at the official rate of the bank's invoice, as an estimate"

	| fund |
	fund := finances emergencyFund.
	self assert: fund target equals: (FSMoney bob: 23700).
	self assert: fund saved equals: (FSMoney bob: 23700).
	self assert: fund isComplete.
	self assert: fund estimate isConverted.
	self assert: fund estimate date equals: (Date year: 2026 month: 11 day: 30)
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testMyEuroExpensesStayInEuros [
	"A web domain paid in euros now and then: it is spent and averaged in euros, and the emergency fund, which covers what I spend in bolivianos, does not grow"

	finances addMovement: (FSExpense
		 on: (Date year: 2026 month: 12 day: 10)
		 account: euros
		 amount: (FSMoney eur: 12)
		 category: 'Web domain').
	self assert: (finances savingsIn: (Month year: 2026 month: 12)) equals: (FSMoneyBag withAll: {
		 (FSMoney bob: -4400).
		 (FSMoney eur: -12) }).
	self assert: finances averageMonthlySpend equals: (FSMoneyBag withAll: {
		 (FSMoney bob: 3950).
		 (FSMoney eur: 6) }).
	self assert: (finances livingExpensesByCategoryIn: FSCurrency eur) asArray equals: { ('Web domain' -> (FSMoney eur: 12)) }.
	self assert: finances emergencyFund target equals: (FSMoney bob: 23700)
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testTheEndOfThisYearIsAlreadyPast [

	| projection |
	projection := finances projections first.
	self assert: projection date equals: (Date year: 2026 month: 12 day: 31).
	self assert: projection change isZero
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testTheMonthsISpendTheMost [

	self assert: (finances monthsByLivingExpensesIn: FSCurrency bob) asArray equals: {
		(Month year: 2026 month: 10).
		(Month year: 2026 month: 12).
		(Month year: 2026 month: 11).
		(Month year: 2027 month: 1) }
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testWhatIOwnInBolivianosAndDollars [

	self assert: (finances balanceOf: bisa) equals: (FSMoney bob: 125484).
	self assert: (finances balanceOf: euros) equals: (FSMoney eur: 1500).
	self assert: finances netWorth equals: (FSMoneyBag withAll: {
		 (FSMoney bob: 125484).
		 (FSMoney eur: 1500) }).
	self assert: (finances netWorthIn: FSCurrency bob) equals: (FSMoney bob: 144999.405s3).
	self assert: (finances netWorthIn: FSCurrency usd) roundedToCents equals: (FSMoney usd: 12393.11s2)
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testWhatISaveEachMonth [

	self assert: (finances savingsIn: (Month year: 2026 month: 11)) equals: (FSMoneyBag with: (FSMoney bob: 134584)).
	self assert: (finances savingsIn: (Month year: 2026 month: 12)) equals: (FSMoneyBag with: (FSMoney bob: -4400))
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testWhatISpendOn [

	self assert: (finances livingExpensesByCategoryIn: FSCurrency bob) asArray equals: {
		('Rent' -> (FSMoney bob: 6500)).
		('Food' -> (FSMoney bob: 3800)).
		('Furniture' -> (FSMoney bob: 3000)).
		('Gifts' -> (FSMoney bob: 700)).
		('Transport' -> (FSMoney bob: 600)) }
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testWhatIWillHaveWhenTheContractEnds [
	"The euros still to come arrive in bolivianos, at the rate the bank paid so far; the euros I hold stay euros"

	| projection |
	projection := finances projections last.
	self assert: projection date equals: (Date year: 2027 month: 10 day: 31).
	self assert: projection income equals: (FSMoneyBag with: (FSMoney bob: 322196)).
	self assert: projection taxes equals: (FSMoneyBag with: (FSMoney bob: 80549)).
	self assert: projection expenses equals: (FSMoneyBag with: (FSMoney bob: 3950 - 200 + (9 * 3950))).
	self assert: projection netWorth equals: (FSMoneyBag withAll: {
		 (FSMoney bob: 327831).
		 (FSMoney eur: 1500) })
]

{ #category : 'tests' }
FSFirstContractYearAcceptanceTest >> testWhenICanPayTheApartment [
	"Homes are priced in dollars: every saving counts, converted to dollars at the latest rates, as an estimate"

	| goal |
	goal := finances apartmentGoal.
	self assert: goal goal equals: (FSMoney usd: 80000).
	self assert: goal saved roundedToCents equals: (FSMoney usd: 10367.47s2).
	self assert: goal monthlyPace roundedToCents equals: (FSMoney usd: 1921.62s2).
	self assert: goal monthsToReach equals: 37.
	self assert: (goal estimate rates collect: [ :each | each value ] as: Array) equals: #( 13.01027s5 11.70s2 ).
	self assert: goal estimate date equals: (Date year: 2026 month: 11 day: 30)
]
