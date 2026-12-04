"
I test FSFinances on small, made-up data. Today is 15 January 2027, so October, November and December 2026 are complete months.
"
Class {
	#name : 'FSFinancesTest',
	#superclass : 'TestCase',
	#instVars : [
		'finances',
		'bisa',
		'euros'
	],
	#category : 'FinancesSimulator-Model-Tests-Core',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Core'
}

{ #category : 'helpers' }
FSFinancesTest >> addUsdRate [

	finances addRate: (FSRate
		 on: (Date year: 2026 month: 11 day: 30)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.7s1)
]

{ #category : 'helpers' }
FSFinancesTest >> firstConversion [

	^ FSBankConversion
		  on: (Date year: 2026 month: 11 day: 30)
		  foreignAmount: (FSMoney eur: 12000)
		  officialRate: 13.01027s5
		  bankRate: 11.507s3
		  total: (FSMoney bob: 138084)
		  discounts: (FSMoney bob: 0)
]

{ #category : 'helpers' }
FSFinancesTest >> receive: aNumber on: aDate [

	^ finances addMovement: (FSIncome
		   on: aDate
		   account: bisa
		   amount: (FSMoney bob: aNumber)
		   category: 'Salary')
]

{ #category : 'running' }
FSFinancesTest >> setUp [

	super setUp.
	finances := FSFinances withClock: (FSFixedClock on: (Date year: 2027 month: 1 day: 15)).
	bisa := finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 5000)).
	euros := finances addAccount: (FSAccount named: 'Euros' openingBalance: (FSMoney eur: 1000))
]

{ #category : 'helpers' }
FSFinancesTest >> spend: aNumber on: aDate category: aString [

	^ finances addMovement: (FSExpense
		   on: aDate
		   account: bisa
		   amount: (FSMoney bob: aNumber)
		   category: aString)
]

{ #category : 'tests - changes' }
FSFinancesTest >> testAccountNamesAreKnown [

	self assert: (finances hasAccountNamed: 'BISA').
	self deny: (finances hasAccountNamed: 'Cash')
]

{ #category : 'tests - changes' }
FSFinancesTest >> testAccountWithMovementsIsInUse [

	| cash |
	cash := finances addAccount: (FSAccount named: 'Cash' openingBalance: (FSMoney bob: 0)).
	self deny: (finances isInUse: cash).
	finances addMovement: (FSTransfer
		 on: (Date year: 2026 month: 11 day: 20)
		 from: bisa
		 to: cash
		 amount: (FSMoney bob: 100)).
	self assert: (finances isInUse: cash).
	self assert: (finances isInUse: bisa).
	self deny: (finances isInUse: euros).
	finances addMovement: (FSExpense
		 on: (Date year: 2026 month: 11 day: 20)
		 account: euros
		 amount: (FSMoney eur: 10)
		 category: 'Food').
	self assert: (finances isInUse: euros)
]

{ #category : 'tests - planning' }
FSFinancesTest >> testApartmentGoalCountsNetWorthBeyondTheEmergencyFund [

	| goal |
	self addUsdRate.
	self spend: 100 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	self spend: 100 on: (Date year: 2026 month: 12 day: 20) category: 'Food'.
	finances addConversion: self firstConversion.
	goal := finances apartmentGoal.
	self assert: goal goal equals: (FSMoney usd: 80000).
	self assert: goal saved equals: (FSMoney usd: 4800 + 13010.27s2 - 600 / 11.7s1)
]

{ #category : 'tests - averages' }
FSFinancesTest >> testAverageMonthlySpendIsZeroWithoutCompleteMonths [

	self spend: 100 on: (Date year: 2027 month: 1 day: 2) category: 'Food'.
	self assert: finances averageMonthlySpend isZero
]

{ #category : 'tests - averages' }
FSFinancesTest >> testAverageMonthlySpendLeavesOutAdaptationMonthsTaxesAndTheCurrentMonth [

	self spend: 9000 on: (Date year: 2026 month: 10 day: 20) category: 'Food'.
	self spend: 3000 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	self spend: 4000 on: (Date year: 2026 month: 12 day: 20) category: 'Food'.
	self spend: 7000 on: (Date year: 2026 month: 12 day: 20) category: 'Impuestos'.
	self spend: 100 on: (Date year: 2027 month: 1 day: 2) category: 'Food'.
	self assert: finances averagedMonths asArray equals: {
		(Month year: 2026 month: 11).
		(Month year: 2026 month: 12) }.
	self assert: finances averageMonthlySpend equals: (FSMoneyBag with: (FSMoney bob: 3500))
]

{ #category : 'tests - balances' }
FSFinancesTest >> testBalanceOfAnAccount [

	self receive: 1000 on: (Date year: 2026 month: 11 day: 30).
	self spend: 300 on: (Date year: 2026 month: 12 day: 1) category: 'Food'.
	finances addMovement: (FSTransfer
		 on: (Date year: 2026 month: 12 day: 2)
		 from: euros
		 to: bisa
		 amountOut: (FSMoney eur: 100)
		 amountIn: (FSMoney bob: 1150)).
	self assert: (finances balanceOf: bisa) equals: (FSMoney bob: 6850).
	self assert: (finances balanceOf: euros) equals: (FSMoney eur: 900)
]

{ #category : 'tests - balances' }
FSFinancesTest >> testBalanceOnADateLeavesOutLaterMovements [

	self receive: 1000 on: (Date year: 2026 month: 11 day: 30).
	self spend: 300 on: (Date year: 2026 month: 12 day: 1) category: 'Food'.
	self assert: (finances balanceOf: bisa on: (Date year: 2026 month: 11 day: 30)) equals: (FSMoney bob: 6000)
]

{ #category : 'tests - exchange' }
FSFinancesTest >> testBankCutAddsUpPerYear [

	finances addConversion: self firstConversion.
	finances addConversion: (FSBankConversion
		 on: (Date year: 2027 month: 2 day: 28)
		 foreignAmount: (FSMoney eur: 1000)
		 officialRate: 13
		 bankRate: 12
		 total: (FSMoney bob: 12000)
		 discounts: (FSMoney bob: 0)).
	self assert: (finances bankCutIn: 2026) equals: (FSMoney bob: 18039.24s2).
	self assert: (finances bankCutIn: 2027) equals: (FSMoney bob: 1000).
	self assert: finances totalBankCut equals: (FSMoney bob: 19039.24s2)
]

{ #category : 'tests - changes' }
FSFinancesTest >> testChangesAreAnnounced [

	| count |
	count := 0.
	finances whenChangedDo: [ count := count + 1 ] for: self.
	self spend: 10 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	finances addRate: (FSRate
		 on: (Date year: 2026 month: 11 day: 30)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.7s1).
	self assert: count equals: 2.
	finances unsubscribe: self.
	self spend: 10 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	self assert: count equals: 2
]

{ #category : 'tests - changes' }
FSFinancesTest >> testChangingSettingsIsAnnouncedOnce [

	| count |
	count := 0.
	finances whenChangedDo: [ count := count + 1 ] for: self.
	finances changeSettings: [ :settings |
		settings emergencyFundMonths: 3.
		settings apartmentGoal: (FSMoney usd: 60000) ].
	self assert: count equals: 1.
	self assert: finances settings emergencyFundMonths equals: 3.
	finances unsubscribe: self
]

{ #category : 'tests - exchange' }
FSFinancesTest >> testConversionsWithoutMatchingIncomeAreReported [

	| conversion |
	conversion := finances addConversion: self firstConversion.
	self assert: finances unmatchedConversions asArray equals: { conversion }.
	self receive: 138084 on: (Date year: 2026 month: 11 day: 30).
	self assert: finances unmatchedConversions isEmpty
]

{ #category : 'tests - balances' }
FSFinancesTest >> testCurrenciesAreThoseOfAccountsThatHoldOrMoveMoney [

	finances addAccount: (FSAccount named: 'Dollars' openingBalance: (FSMoney usd: 0)).
	self assert: finances currencies equals: {
		FSCurrency bob.
		FSCurrency eur }.
	self spend: 10 on: (Date year: 2026 month: 11 day: 2) category: 'Food'.
	finances addMovement: (FSExpense
		 on: (Date year: 2026 month: 11 day: 3)
		 account: (finances accounts detect: [ :each | each name = 'Dollars' ])
		 amount: (FSMoney usd: 1)
		 category: 'Food').
	self assert: finances currencies equals: {
		FSCurrency bob.
		FSCurrency eur.
		FSCurrency usd }
]

{ #category : 'tests - exchange' }
FSFinancesTest >> testEffectiveRateAveragesTheConversionsOfACurrency [

	finances addConversion: self firstConversion.
	finances addConversion: (FSBankConversion
		 on: (Date year: 2027 month: 2 day: 28)
		 foreignAmount: (FSMoney eur: 8000)
		 officialRate: 13
		 bankRate: 12
		 total: (FSMoney bob: 96000)
		 discounts: (FSMoney bob: 0)).
	self assert: (finances effectiveRateFor: FSCurrency eur) equals: 138084 + 96000 / 20000
]

{ #category : 'tests - planning' }
FSFinancesTest >> testEmergencyFundIsSixMonthsOfAverageSpendFilledFirst [

	| fund |
	finances addConversion: self firstConversion.
	self spend: 3000 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	self spend: 4000 on: (Date year: 2026 month: 12 day: 20) category: 'Food'.
	fund := finances emergencyFund.
	self assert: fund target equals: (FSMoney bob: 21000).
	self assert: fund saved equals: (FSMoney bob: 11010.27s2).
	self deny: fund isComplete.
	self receive: 50000 on: (Date year: 2026 month: 12 day: 30).
	fund := finances emergencyFund.
	self assert: fund saved equals: (FSMoney bob: 21000).
	self assert: fund isComplete.
	self spend: 70000 on: (Date year: 2026 month: 12 day: 31) category: 'Car'.
	fund := finances emergencyFund.
	self assert: fund target equals: (FSMoney bob: 231000).
	self assert: (finances netWorthIn: FSCurrency bob) isNegative.
	self assert: fund saved equals: (FSMoney bob: 0)
]

{ #category : 'tests - months' }
FSFinancesTest >> testForeignExpensesStayInTheirCurrency [

	self spend: 50 on: (Date year: 2026 month: 11 day: 30) category: 'Food'.
	finances addMovement: (FSExpense
		 on: (Date year: 2026 month: 11 day: 30)
		 account: euros
		 amount: (FSMoney eur: 10)
		 category: 'Books').
	self assert: (finances expensesIn: (Month year: 2026 month: 11)) equals: (FSMoneyBag withAll: {
		 (FSMoney bob: 50).
		 (FSMoney eur: 10) })
]

{ #category : 'tests - months' }
FSFinancesTest >> testIncomeExpensesTaxesAndSavingsOfAMonth [

	| november |
	november := Month year: 2026 month: 11.
	self receive: 138084 on: (Date year: 2026 month: 11 day: 30).
	self spend: 3000 on: (Date year: 2026 month: 11 day: 10) category: 'Food'.
	self spend: 500 on: (Date year: 2026 month: 11 day: 15) category: 'Impuestos'.
	self spend: 99 on: (Date year: 2026 month: 12 day: 1) category: 'Food'.
	self assert: (finances incomeIn: november) equals: (FSMoneyBag with: (FSMoney bob: 138084)).
	self assert: (finances expensesIn: november) equals: (FSMoneyBag with: (FSMoney bob: 3500)).
	self assert: (finances taxesIn: november) equals: (FSMoneyBag with: (FSMoney bob: 500)).
	self assert: (finances livingExpensesIn: november) equals: (FSMoneyBag with: (FSMoney bob: 3000)).
	self assert: (finances savingsIn: november) equals: (FSMoneyBag with: (FSMoney bob: 138084 - 3500))
]

{ #category : 'tests - changes' }
FSFinancesTest >> testKnowsWhetherAnyoneListens [

	self deny: finances hasListeners.
	finances whenChangedDo: [ ] for: self.
	self assert: finances hasListeners.
	finances unsubscribe: self.
	self deny: finances hasListeners
]

{ #category : 'tests - months' }
FSFinancesTest >> testLivingExpensesByCategoryPutTheLargestFirst [

	self spend: 100 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	self spend: 50 on: (Date year: 2026 month: 12 day: 20) category: 'Food'.
	self spend: 400 on: (Date year: 2026 month: 12 day: 21) category: 'Rent'.
	self spend: 9000 on: (Date year: 2026 month: 12 day: 20) category: 'Impuestos'.
	finances addMovement: (FSExpense
		 on: (Date year: 2026 month: 12 day: 22)
		 account: euros
		 amount: (FSMoney eur: 10)
		 category: 'Books').
	self assert: (finances livingExpensesByCategoryIn: FSCurrency bob) asArray equals: {
		('Rent' -> (FSMoney bob: 400)).
		('Food' -> (FSMoney bob: 150)) }.
	self assert: (finances livingExpensesByCategoryIn: FSCurrency eur) asArray equals: { ('Books' -> (FSMoney eur: 10)) }.
	self
		assert: (finances livingExpensesByCategoryOf: (finances movementsIn: (Month year: 2026 month: 11)) in: FSCurrency bob) asArray
		equals: { ('Food' -> (FSMoney bob: 100)) }
]

{ #category : 'tests - months' }
FSFinancesTest >> testMonthsByLivingExpensesPutTheMostExpensiveFirst [

	self spend: 100 on: (Date year: 2026 month: 10 day: 20) category: 'Food'.
	self spend: 300 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	self spend: 9000 on: (Date year: 2026 month: 12 day: 20) category: 'Impuestos'.
	self spend: 200 on: (Date year: 2026 month: 12 day: 20) category: 'Food'.
	self assert: ((finances monthsByLivingExpensesIn: FSCurrency bob) first: 3) asArray equals: {
		(Month year: 2026 month: 11).
		(Month year: 2026 month: 12).
		(Month year: 2026 month: 10) }
]

{ #category : 'tests - months' }
FSFinancesTest >> testMonthsRunFromTheFirstMovementToToday [

	self spend: 10 on: (Date year: 2026 month: 10 day: 20) category: 'Food'.
	self assert: finances months asArray equals: {
		(Month year: 2026 month: 10).
		(Month year: 2026 month: 11).
		(Month year: 2026 month: 12).
		(Month year: 2027 month: 1) }
]

{ #category : 'tests - balances' }
FSFinancesTest >> testNetWorthConvertsEveryAccount [

	finances addConversion: self firstConversion.
	self addUsdRate.
	self assert: (finances netWorthIn: FSCurrency bob) equals: (FSMoney bob: 5000 + 13010.27s2).
	self assert: (finances netWorthIn: FSCurrency usd) equals: (FSMoney usd: 5000 + 13010.27s2 / 11.7s1)
]

{ #category : 'tests - exchange' }
FSFinancesTest >> testNewReferenceRatesAreAChange [

	| changes |
	changes := 0.
	finances whenChangedDo: [ changes := changes + 1 ] for: self.
	finances referenceRates: #(  ).
	self assert: changes equals: 1
]

{ #category : 'tests - planning' }
FSFinancesTest >> testProjectionAddsPlannedPaymentsAndTakesOffTaxesAndSpend [

	| projection |
	finances addConversion: self firstConversion.
	self spend: 3000 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	self spend: 4000 on: (Date year: 2026 month: 12 day: 20) category: 'Food'.
	self spend: 100 on: (Date year: 2027 month: 1 day: 2) category: 'Food'.
	finances
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 2 day: 28) amount: (FSMoney eur: 10000) invoiced: true);
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 3 day: 31) amount: (FSMoney eur: 1000) invoiced: false);
		addPlannedPayment: (FSPlannedPayment on: (Date year: 2027 month: 6 day: 30) amount: (FSMoney eur: 10000) invoiced: true).
	projection := finances projectionOn: (Date year: 2027 month: 3 day: 31).
	self assert: projection startingNetWorth equals: finances netWorth.
	self assert: projection income equals: (FSMoneyBag with: (FSMoney bob: 11000 * 11.507s3)).
	self assert: projection taxes equals: (FSMoneyBag with: (FSMoney bob: 10000 * 11.507s3 / 4)).
	self assert: projection expenses equals: (FSMoneyBag with: (FSMoney bob: 3500 - 100 + (2 * 3500))).
	self assert: projection netWorth equals: projection startingNetWorth + projection income - projection taxes - projection expenses
]

{ #category : 'tests - planning' }
FSFinancesTest >> testProjectionsForTheSettingsDates [

	finances addConversion: self firstConversion.
	self assert: (finances projections collect: [ :each | each date ]) equals: {
		(Date year: 2026 month: 12 day: 31).
		(Date year: 2027 month: 10 day: 31) }
]

{ #category : 'tests - exchange' }
FSFinancesTest >> testReferenceRatesConvertButAreNotSaved [

	finances referenceRates: { (FSRate
		 referenceOn: (Date year: 2027 month: 1 day: 14)
		 from: FSCurrency eur
		 to: FSCurrency bob
		 value: 13) }.
	self assert: (finances netWorthIn: FSCurrency bob) equals: (FSMoney bob: 5000 + 13000).
	self assert: finances rates isEmpty.
	self deny: (FSFinances stonAllInstVarNames includes: #referenceRates)
]

{ #category : 'tests - changes' }
FSFinancesTest >> testReplacingMovementsKeepsAppData [

	| conversion |
	conversion := finances addConversion: self firstConversion.
	self spend: 10 on: (Date year: 2026 month: 11 day: 20) category: 'Food'.
	finances replaceMovements: { (FSIncome
		 on: (Date year: 2026 month: 11 day: 30)
		 account: bisa
		 amount: (FSMoney bob: 138084)
		 category: 'Salary') }.
	self assert: finances movements size equals: 1.
	self assert: finances conversions asArray equals: { conversion }
]

{ #category : 'tests - months' }
FSFinancesTest >> testTaxCategoriesIgnoreCase [

	self spend: 500 on: (Date year: 2026 month: 11 day: 15) category: 'IMPUESTO'.
	self spend: 200 on: (Date year: 2026 month: 11 day: 16) category: 'impuestos'.
	self assert: (finances taxesIn: (Month year: 2026 month: 11)) equals: (FSMoneyBag with: (FSMoney bob: 700))
]

{ #category : 'tests - exchange' }
FSFinancesTest >> testTotalBankCutRatio [
	"What the bank kept, out of what all the invoices were worth at the official rate"

	self assert: finances totalBankCutRatio equals: 0.
	finances addConversion: self firstConversion.
	finances addConversion: (FSBankConversion
		 on: (Date year: 2027 month: 2 day: 28)
		 foreignAmount: (FSMoney eur: 1000)
		 officialRate: 13
		 bankRate: 12
		 total: (FSMoney bob: 12000)
		 discounts: (FSMoney bob: 0)).
	self assert: finances totalBankCutRatio equals: 19039.24s2 / 169123.24s2
]

{ #category : 'tests - months' }
FSFinancesTest >> testTransfersAreNeitherIncomeNorExpense [

	finances addMovement: (FSTransfer
		 on: (Date year: 2026 month: 11 day: 2)
		 from: bisa
		 to: bisa
		 amount: (FSMoney bob: 100)).
	self assert: (finances savingsIn: (Month year: 2026 month: 11)) isZero
]
