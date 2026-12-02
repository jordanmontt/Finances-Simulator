"
I am the script that makes up the demo data, to try the app without real data. Day after day, from six months ago up to today included, I spend as someone living in Cochabamba would: rent, bills, food, coffee, transport, leisure on Saturdays, now and then health. I add three contract payments with their bank invoices and taxes, a dollar rate and the payments still to come.

My amounts come from a random generator with a fixed seed, so the demo is the same every time on the same day. Dates are counted from the finances' today, so the demo always looks current.
"
Class {
	#name : 'FSDemoData',
	#superclass : 'Object',
	#instVars : [
		'finances',
		'firstMonth',
		'random'
	],
	#category : 'FinancesSimulator-Model-Demo',
	#package : 'FinancesSimulator-Model',
	#tag : 'Demo'
}

{ #category : 'filling' }
FSDemoData class >> fill: aFinances [

	^ self new
		  setFinances: aFinances;
		  fill
]

{ #category : 'private' }
FSDemoData >> amountBetween: aLow and: aHigh [

	^ aLow + (random next * (aHigh - aLow)) rounded
]

{ #category : 'private' }
FSDemoData >> buyFood: aNumber on: aDate from: anAccount [
	"Not random, so that the amounts stay those of the seed"

	self record: ((self
		  expenseOf: aNumber
		  on: aDate
		  in: 'Food'
		  from: anAccount)
			 subcategory: 'Groceries';
			 note: (#( 'Supermarket' 'La Cancha market' 'Bakery' 'Butcher' ) atWrap: aDate dayOfMonth);
			 yourself)
]

{ #category : 'private' }
FSDemoData >> dayOfMonth: anIndex day: aDay [
	"The day aDay of the month anIndex months after the first one"

	| month |
	month := firstMonth.
	anIndex timesRepeat: [ month := month next ].
	^ Date year: month year month: month monthIndex day: aDay
]

{ #category : 'private' }
FSDemoData >> expenseOf: aNumber on: aDate in: aCategory from: anAccount [

	^ FSExpense
		  on: aDate
		  account: anAccount
		  amount: (FSMoney bob: aNumber)
		  category: aCategory
]

{ #category : 'filling' }
FSDemoData >> fill [

	| bank cash day |
	bank := finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 4000)).
	cash := finances addAccount: (FSAccount named: 'Cash' openingBalance: (FSMoney bob: 300)).
	finances addAccount: (FSAccount named: 'Wise' openingBalance: (FSMoney eur: 1500)).
	finances addAccount: (FSAccount named: 'Dollars' openingBalance: (FSMoney usd: 2000)).
	finances addRate: (FSRate
		 on: (self dayOfMonth: 0 day: 1)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.96s2).
	day := self dayOfMonth: 0 day: 1.
	[ day <= finances today ] whileTrue: [
		self liveOn: day bank: bank cash: cash.
		day := day addDays: 1 ].
	self
		receive: 9500
		inMonth: 0
		bankRate: 11.507s3
		officialRate: 13.01027s5
		invoiced: false
		into: bank.
	self
		receive: 9500
		inMonth: 2
		bankRate: 11.52s2
		officialRate: 12.98s2
		invoiced: true
		into: bank.
	self
		receive: 9000
		inMonth: 4
		bankRate: 11.49s2
		officialRate: 13.05s2
		invoiced: true
		into: bank.
	self planAhead
]

{ #category : 'filling' }
FSDemoData >> liveOn: aDate bank: aBank cash: aCash [
	"What one day costs"

	aDate dayOfMonth = 1 ifTrue: [
		self
			spend: 3500
			on: aDate
			in: 'Rent'
			from: aBank ].
	aDate dayOfMonth = 8 ifTrue: [
		self
			spend: 250
			on: aDate
			in: 'Internet'
			from: aBank.
		self
			spend: 120
			on: aDate
			in: 'Phone'
			from: aBank ].
	(#( 1 15 ) includes: aDate dayOfMonth) ifTrue: [
		finances addMovement: (FSTransfer
			 on: aDate
			 from: aBank
			 to: aCash
			 amount: (FSMoney bob: 1000)) ].
	self
		spend: (self amountBetween: 12 and: 30)
		on: aDate
		in: 'Coffee'
		from: aCash.
	self
		spend: (self amountBetween: 10 and: 45)
		on: aDate
		in: 'Transport'
		from: aCash.
	random next < 0.35 ifTrue: [ self buyFood: (self amountBetween: 80 and: 450) on: aDate from: aBank ].
	aDate dayOfWeekName = #Saturday ifTrue: [
		self
			spend: (self amountBetween: 100 and: 450)
			on: aDate
			in: 'Leisure'
			from: aBank ].
	random next < 0.03 ifTrue: [
		self
			spend: (self amountBetween: 100 and: 900)
			on: aDate
			in: 'Health'
			from: aBank ]
]

{ #category : 'filling' }
FSDemoData >> planAhead [

	| today |
	today := finances today.
	finances
		addPlannedPayment: (FSPlannedPayment on: (today addMonths: 2) amount: (FSMoney eur: 9500) invoiced: true);
		addPlannedPayment: (FSPlannedPayment on: (today addMonths: 4) amount: (FSMoney eur: 9500) invoiced: true);
		addPlannedPayment: (FSPlannedPayment on: (today addMonths: 6) amount: (FSMoney eur: 9000) invoiced: true).
	finances changeSettings: [ :settings |
		settings
			adaptationMonths: { firstMonth };
			projectionDates: {
				(today addMonths: 3).
				(today addMonths: 10) } ]
]

{ #category : 'filling' }
FSDemoData >> receive: aNumberOfEuros inMonth: anIndex bankRate: aBankRate officialRate: anOfficialRate invoiced: aBoolean into: anAccount [
	"A contract payment: the bank's invoice and the income it is the detail of; an invoiced payment pays 25 % of taxes"

	| date total |
	date := self dayOfMonth: anIndex day: 25.
	date > finances today ifTrue: [ ^ self ].
	total := FSMoney bob: aNumberOfEuros * aBankRate.
	finances addConversion: (FSBankConversion
		 on: date
		 foreignAmount: (FSMoney eur: aNumberOfEuros)
		 officialRate: anOfficialRate
		 bankRate: aBankRate
		 total: total
		 discounts: (FSMoney bob: 0)).
	finances addMovement: (FSIncome
		 on: date
		 account: anAccount
		 amount: total
		 category: 'Salary').
	aBoolean ifTrue: [
		self
			spend: (total * (1 / 4)) roundedToCents amount
			on: (date addDays: 3)
			in: 'impuestos'
			from: anAccount ]
]

{ #category : 'private' }
FSDemoData >> record: anExpense [
	"Expenses after today have not happened yet"

	anExpense date > finances today ifTrue: [ ^ self ].
	finances addMovement: anExpense
]

{ #category : 'initialization' }
FSDemoData >> setFinances: aFinances [

	finances := aFinances.
	random := Random seed: 42.
	firstMonth := aFinances today month.
	5 timesRepeat: [ firstMonth := firstMonth previous ]
]

{ #category : 'private' }
FSDemoData >> spend: aNumber on: aDate in: aCategory from: anAccount [

	self record: (self
		 expenseOf: aNumber
		 on: aDate
		 in: aCategory
		 from: anAccount)
]
