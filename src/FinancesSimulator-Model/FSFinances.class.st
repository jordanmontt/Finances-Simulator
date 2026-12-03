"
I am the user's finances: accounts, the movements imported from Money Manager, exchange rates, the bank conversions copied from the bank's invoices, the payments still expected from the contract, and the settings.

I answer what the app shows: balances and net worth, income, expenses and savings per month, the average monthly spend, the emergency fund, the apartment goal and the projections. Amounts per month are in bolivianos.

I announce FSFinancesChanged after every change, so the UI and the store can follow me without my knowing them. My clock says what day today is; tests give me a fixed one.
"
Class {
	#name : 'FSFinances',
	#superclass : 'Object',
	#instVars : [
		'accounts',
		'movements',
		'rates',
		'conversions',
		'plannedPayments',
		'settings',
		'clock',
		'announcer'
	],
	#category : 'FinancesSimulator-Model-Core',
	#package : 'FinancesSimulator-Model',
	#tag : 'Core'
}

{ #category : 'ston persistence' }
FSFinances class >> stonAllInstVarNames [
	"The clock and the subscriptions belong to this session, not to the saved data"

	^ super stonAllInstVarNames copyWithoutAll: #( #clock #announcer )
]

{ #category : 'instance creation' }
FSFinances class >> withClock: aClock [

	^ self new setClock: aClock
]

{ #category : 'accounts' }
FSFinances >> accounts [

	^ accounts asArray
]

{ #category : 'accounts' }
FSFinances >> addAccount: anAccount [

	accounts add: anAccount.
	self announceChange.
	^ anAccount
]

{ #category : 'exchange' }
FSFinances >> addConversion: aConversion [

	conversions add: aConversion.
	self announceChange.
	^ aConversion
]

{ #category : 'movements' }
FSFinances >> addMovement: aMovement [

	movements add: aMovement.
	self announceChange.
	^ aMovement
]

{ #category : 'planning' }
FSFinances >> addPlannedPayment: aPlannedPayment [

	plannedPayments add: aPlannedPayment.
	self announceChange.
	^ aPlannedPayment
]

{ #category : 'exchange' }
FSFinances >> addRate: aRate [

	rates add: aRate.
	self announceChange.
	^ aRate
]

{ #category : 'announcements' }
FSFinances >> announceChange [

	announcer announce: FSFinancesChanged new
]

{ #category : 'planning' }
FSFinances >> apartmentGoal [
	"The goal gets the net worth beyond the emergency fund. The pace is the savings per month the last projection expects"

	| goal currency fund saved |
	goal := settings apartmentGoal.
	currency := goal currency.
	fund := self rateBook convert: self emergencyFund saved to: currency on: self today.
	saved := (self netWorthIn: currency) - fund max: (FSMoney zero: currency).
	^ FSGoalProgress goal: goal saved: saved monthlyPace: (self monthlyPaceIn: currency)
]

{ #category : 'averages' }
FSFinances >> averageMonthlySpend [

	| months |
	months := self averagedMonths.
	months ifEmpty: [ ^ FSMoney zero: FSCurrency bob ].
	^ (months inject: (FSMoney zero: FSCurrency bob) into: [ :sum :each | sum + (self livingExpensesIn: each) ]) / months size
]

{ #category : 'averages' }
FSFinances >> averagedMonths [
	"Answer the complete months that averages are made of: adaptation months and the current month are left out"

	| current |
	current := self today month.
	^ self months select: [ :each | each start < current start and: [ (settings isAdaptation: each) not ] ]
]

{ #category : 'balances' }
FSFinances >> balanceOf: anAccount [

	^ self balanceOf: anAccount on: self today
]

{ #category : 'balances' }
FSFinances >> balanceOf: anAccount on: aDate [

	^ movements inject: anAccount openingBalance into: [ :balance :each |
		  each date <= aDate
			  ifTrue: [ balance + (each effectOn: anAccount) ]
			  ifFalse: [ balance ] ]
]

{ #category : 'exchange' }
FSFinances >> bankCutIn: aYear [

	^ self totalBankCutOf: (conversions select: [ :each | each date year = aYear ])
]

{ #category : 'months' }
FSFinances >> bolivianosOf: someMovements [
	"Add up the amounts of incomes or expenses, each converted to bolivianos on its date"

	| book bob |
	book := self rateBook.
	bob := FSCurrency bob.
	^ someMovements inject: (FSMoney zero: bob) into: [ :sum :each | sum + (book convert: each amount to: bob on: each date) ]
]

{ #category : 'settings' }
FSFinances >> changeSettings: aBlock [
	"Change the settings in aBlock, then announce one change"

	aBlock value: settings.
	self announceChange
]

{ #category : 'exchange' }
FSFinances >> conversions [

	^ conversions asArray sort: [ :a :b | a date <= b date ]
]

{ #category : 'exchange' }
FSFinances >> effectiveRateFor: aCurrency [
	"Answer the bolivianos the bank paid, on average, for one unit of aCurrency"

	| relevant |
	relevant := conversions select: [ :each | each currency = aCurrency ].
	relevant ifEmpty: [ FSMissingRate signalFrom: aCurrency to: FSCurrency bob ].
	^ (relevant inject: 0 into: [ :sum :each | sum + each total amount ])
	  / (relevant inject: 0 into: [ :sum :each | sum + each foreignAmount amount ])
]

{ #category : 'planning' }
FSFinances >> emergencyFund [

	| target zero saved |
	target := self averageMonthlySpend * settings emergencyFundMonths.
	zero := FSMoney zero: FSCurrency bob.
	saved := ((self netWorthIn: FSCurrency bob) max: zero) min: target.
	^ FSEmergencyFund target: target saved: saved
]

{ #category : 'planning' }
FSFinances >> expectedSpendUntil: aDate [
	"What is left of the average spend this month, plus the average spend of every later month up to aDate"

	| average current zero |
	zero := FSMoney zero: FSCurrency bob.
	aDate < self today ifTrue: [ ^ zero ].
	average := self averageMonthlySpend.
	current := self today month.
	^ (average - (self livingExpensesIn: current) max: zero) + (average * (self monthsFromTodayTo: aDate))
]

{ #category : 'months' }
FSFinances >> expensesIn: aMonth [

	^ self bolivianosOf: ((self movementsIn: aMonth) select: [ :each | each isExpense ])
]

{ #category : 'accounts' }
FSFinances >> hasAccountNamed: aString [

	^ accounts anySatisfy: [ :each | each name = aString ]
]

{ #category : 'announcements' }
FSFinances >> hasListeners [
	"Answer whether something still listens to my changes, such as an open window or a store"

	^ announcer numberOfSubscriptions > 0
]

{ #category : 'movements' }
FSFinances >> importBackup: aMoneyManagerBackup [
	"Replace every movement with the backup's. Its accounts I know keep their opening balance; the others are added at zero, as Money Manager starts them, in its order. Everything is checked first: on an error, nothing changes"

	| accountsByName newMovements |
	accountsByName := Dictionary new.
	aMoneyManagerBackup accountNames do: [ :name |
		| currency |
		currency := aMoneyManagerBackup currencyOfAccountNamed: name.
		accountsByName at: name put: (accounts
			 detect: [ :each | each name = name ]
			 ifFound: [ :account |
				 account currency = currency ifFalse: [
					 FSInvalidInput signal:
						 'The account ' , name , ' is in ' , currency code , ' in Money Manager, but in ' , account currency code
						 , ' here. Nothing was imported.' ].
				 account ]
			 ifNone: [ FSAccount named: name openingBalance: (FSMoney zero: currency) ]) ].
	newMovements := aMoneyManagerBackup movementsOn: accountsByName.
	aMoneyManagerBackup accountNames do: [ :name |
		| account |
		account := accountsByName at: name.
		(accounts includes: account) ifFalse: [ accounts add: account ] ].
	movements := newMovements asOrderedCollection.
	self announceChange
]

{ #category : 'months' }
FSFinances >> incomeIn: aMonth [

	^ self bolivianosOf: ((self movementsIn: aMonth) select: [ :each | each isIncome ])
]

{ #category : 'initialization' }
FSFinances >> initialize [

	super initialize.
	accounts := OrderedCollection new.
	movements := OrderedCollection new.
	rates := OrderedCollection new.
	conversions := OrderedCollection new.
	plannedPayments := OrderedCollection new.
	settings := FSSettings new.
	clock := FSClock new.
	announcer := Announcer new
]

{ #category : 'accounts' }
FSFinances >> isInUse: anAccount [
	"Answer whether a movement takes money in or out of anAccount"

	^ movements anySatisfy: [ :each | each involves: anAccount ]
]

{ #category : 'testing' }
FSFinances >> isLivingExpense: aMovement [

	^ aMovement isExpense and: [ (self isTax: aMovement) not ]
]

{ #category : 'testing' }
FSFinances >> isTax: aMovement [

	^ aMovement isExpense and: [ settings isTaxCategory: aMovement category ]
]

{ #category : 'months' }
FSFinances >> livingExpensesByCategory [

	^ self livingExpensesByCategoryOf: movements
]

{ #category : 'months' }
FSFinances >> livingExpensesByCategoryIn: aMonth [

	^ self livingExpensesByCategoryOf: (self movementsIn: aMonth)
]

{ #category : 'months' }
FSFinances >> livingExpensesByCategoryOf: someMovements [
	"Answer category -> total associations, the largest first"

	| byCategory |
	byCategory := (someMovements select: [ :each | self isLivingExpense: each ]) groupedBy: [ :each | each category ].
	^ (byCategory associations collect: [ :each | each key -> (self bolivianosOf: each value) ]) sort: [ :a :b | a value >= b value ]
]

{ #category : 'months' }
FSFinances >> livingExpensesIn: aMonth [

	^ self bolivianosOf: ((self movementsIn: aMonth) select: [ :each | self isLivingExpense: each ])
]

{ #category : 'planning' }
FSFinances >> monthlyPaceIn: aCurrency [
	"Answer the savings per month that the projection to the last projection date expects"

	| projection months |
	projection := self projectionOn: settings projectionDates last.
	months := (self monthsFromTodayTo: projection date) max: 1.
	^ self rateBook convert: projection change / months to: aCurrency on: self today
]

{ #category : 'months' }
FSFinances >> months [
	"Answer every month from the first movement's to today's, empty ones included"

	| month last result |
	last := self today month.
	month := movements ifEmpty: [ last ] ifNotEmpty: [ self movements first month ].
	result := OrderedCollection new.
	[ month start <= last start ] whileTrue: [
		result add: month.
		month := month next ].
	^ result asArray
]

{ #category : 'months' }
FSFinances >> monthsByLivingExpenses [

	| expenses |
	expenses := self months collect: [ :each | each -> (self livingExpensesIn: each) ].
	^ (expenses asArray sort: [ :a :b | a value >= b value ]) collect: [ :each | each key ]
]

{ #category : 'planning' }
FSFinances >> monthsFromTodayTo: aDate [
	"Answer how many months after the current one there are up to aDate's month"

	| today |
	today := self today.
	^ aDate year - today year * 12 + aDate monthIndex - today monthIndex
]

{ #category : 'movements' }
FSFinances >> movements [

	^ movements asArray sort: [ :a :b | a date <= b date ]
]

{ #category : 'movements' }
FSFinances >> movementsIn: aMonth [

	^ movements select: [ :each | each month = aMonth ]
]

{ #category : 'balances' }
FSFinances >> netWorthIn: aCurrency [

	^ self netWorthIn: aCurrency on: self today
]

{ #category : 'balances' }
FSFinances >> netWorthIn: aCurrency on: aDate [

	| book |
	book := self rateBook.
	^ accounts
		  inject: (FSMoney zero: aCurrency)
		  into: [ :sum :each | sum + (book convert: (self balanceOf: each on: aDate) to: aCurrency on: aDate) ]
]

{ #category : 'planning' }
FSFinances >> plannedPayments [

	^ plannedPayments asArray sort: [ :a :b | a date <= b date ]
]

{ #category : 'planning' }
FSFinances >> projectionOn: aDate [

	| today upcoming income taxes |
	today := self today.
	upcoming := plannedPayments select: [ :each | each date > today and: [ each date <= aDate ] ].
	income := FSMoney zero: FSCurrency bob.
	taxes := FSMoney zero: FSCurrency bob.
	upcoming do: [ :each |
		| bolivianos |
		bolivianos := FSMoney bob: each amount amount * (self effectiveRateFor: each currency).
		income := income + bolivianos.
		each isInvoiced ifTrue: [ taxes := taxes + (bolivianos * settings maximumTaxRate) ] ].
	^ FSProjection
		  on: aDate
		  startingNetWorth: (self netWorthIn: FSCurrency bob)
		  income: income
		  taxes: taxes
		  expenses: (self expectedSpendUntil: aDate)
]

{ #category : 'planning' }
FSFinances >> projections [

	^ settings projectionDates collect: [ :each | self projectionOn: each ]
]

{ #category : 'exchange' }
FSFinances >> rateBook [
	"The rates entered by hand, plus the official rates printed on the bank's invoices"

	| book |
	book := FSRateBook new.
	rates do: [ :each | book addRate: each ].
	conversions do: [ :each | book addRate: each officialRateEntry ].
	^ book
]

{ #category : 'exchange' }
FSFinances >> rates [

	^ rates asArray sort: [ :a :b | a date <= b date ]
]

{ #category : 'accounts' }
FSFinances >> removeAccount: anAccount [

	accounts remove: anAccount.
	self announceChange
]

{ #category : 'exchange' }
FSFinances >> removeConversion: aConversion [

	conversions remove: aConversion.
	self announceChange
]

{ #category : 'movements' }
FSFinances >> removeMovement: aMovement [

	movements remove: aMovement.
	self announceChange
]

{ #category : 'planning' }
FSFinances >> removePlannedPayment: aPlannedPayment [

	plannedPayments remove: aPlannedPayment.
	self announceChange
]

{ #category : 'exchange' }
FSFinances >> removeRate: aRate [

	rates remove: aRate.
	self announceChange
]

{ #category : 'movements' }
FSFinances >> replaceMovements: aCollection [
	"Replace every movement, as a new Money Manager import does. Rates, conversions, planned payments and settings stay"

	movements := aCollection asOrderedCollection.
	self announceChange
]

{ #category : 'months' }
FSFinances >> savingsIn: aMonth [

	^ (self incomeIn: aMonth) - (self expensesIn: aMonth)
]

{ #category : 'initialization' }
FSFinances >> setClock: aClock [

	clock := aClock
]

{ #category : 'accessing' }
FSFinances >> settings [

	^ settings
]

{ #category : 'months' }
FSFinances >> taxesIn: aMonth [

	^ self bolivianosOf: ((self movementsIn: aMonth) select: [ :each | self isTax: each ])
]

{ #category : 'accessing' }
FSFinances >> today [

	^ clock today
]

{ #category : 'exchange' }
FSFinances >> totalBankCut [

	^ self totalBankCutOf: conversions
]

{ #category : 'exchange' }
FSFinances >> totalBankCutOf: someConversions [

	^ someConversions inject: (FSMoney zero: FSCurrency bob) into: [ :sum :each | sum + each bankCut ]
]

{ #category : 'exchange' }
FSFinances >> totalBankCutRatio [
	"What the bank kept, out of what the invoices were worth at the official rate; 0 without invoices"

	| officialValue |
	conversions ifEmpty: [ ^ 0 ].
	officialValue := conversions inject: (FSMoney zero: FSCurrency bob) into: [ :sum :each | sum + each officialValue ].
	^ self totalBankCut ratioTo: officialValue
]

{ #category : 'exchange' }
FSFinances >> unmatchedConversions [
	"Answer the conversions whose income is not among the imported movements"

	^ self conversions reject: [ :conversion | movements anySatisfy: [ :each | conversion matches: each ] ]
]

{ #category : 'announcements' }
FSFinances >> unsubscribe: aSubscriber [

	announcer unsubscribe: aSubscriber
]

{ #category : 'announcements' }
FSFinances >> whenChangedDo: aBlock for: aSubscriber [

	announcer when: FSFinancesChanged do: aBlock for: aSubscriber
]
