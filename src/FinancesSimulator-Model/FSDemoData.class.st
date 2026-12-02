"
I fill finances with made-up data, to try the app without real data: six months of movements up to today, three bank invoices with their incomes and taxes, an exchange rate and the payments still to come. Dates are counted from the finances' today, so the demo always looks current.
"
Class {
	#name : 'FSDemoData',
	#superclass : 'Object',
	#instVars : [
		'finances',
		'firstMonth'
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
FSDemoData >> add: aMovement [
	"Movements after today have not happened yet"

	aMovement date > finances today ifTrue: [ ^ self ].
	finances addMovement: aMovement
]

{ #category : 'private' }
FSDemoData >> dayOfMonth: anIndex day: aDay [
	"The day aDay of the month anIndex months after the first one"

	| month |
	month := firstMonth.
	anIndex timesRepeat: [ month := month next ].
	^ Date year: month year month: month monthIndex day: aDay
]

{ #category : 'filling' }
FSDemoData >> fill [

	| bank cash |
	bank := finances addAccount: (FSAccount named: 'BISA' openingBalance: (FSMoney bob: 4000)).
	cash := finances addAccount: (FSAccount named: 'Cash' openingBalance: (FSMoney bob: 300)).
	finances addAccount: (FSAccount named: 'Wise' openingBalance: (FSMoney eur: 1500)).
	finances addAccount: (FSAccount named: 'Dollars' openingBalance: (FSMoney usd: 2000)).
	finances addRate: (FSRate
		 on: (self dayOfMonth: 0 day: 1)
		 from: FSCurrency usd
		 to: FSCurrency bob
		 value: 11.96s2).
	0 to: 5 do: [ :month | self fillMonth: month bank: bank cash: cash ].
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
FSDemoData >> fillMonth: anIndex bank: aBank cash: aCash [

	self
		spend: 3500
		on: anIndex
		day: 1
		in: 'Rent'
		from: aBank.
	self
		spend: (#( 2100 1850 2300 2050 2600 1900 ) at: anIndex + 1)
		on: anIndex
		day: 5
		in: 'Food'
		from: aBank.
	self
		spend: (#( 350 420 380 500 410 390 ) at: anIndex + 1)
		on: anIndex
		day: 10
		in: 'Transport'
		from: aBank.
	self
		spend: (#( 400 250 600 350 900 300 ) at: anIndex + 1)
		on: anIndex
		day: 20
		in: 'Leisure'
		from: aBank.
	self
		spend: 200
		on: anIndex
		day: 22
		in: 'Coffee'
		from: aCash.
	(#( 2 4 ) includes: anIndex) ifTrue: [
		self
			spend: 650 * anIndex / 2
			on: anIndex
			day: 18
			in: 'Health'
			from: aBank ].
	self add: (FSTransfer
		 on: (self dayOfMonth: anIndex day: 12)
		 from: aBank
		 to: aCash
		 amount: (FSMoney bob: 500))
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
	self add: (FSIncome
		 on: date
		 account: anAccount
		 amount: total
		 category: 'Salary').
	aBoolean ifTrue: [
		self
			spend: (total * (1 / 4)) roundedToCents amount
			on: anIndex
			day: 28
			in: 'impuestos'
			from: anAccount ]
]

{ #category : 'initialization' }
FSDemoData >> setFinances: aFinances [

	finances := aFinances.
	firstMonth := aFinances today month.
	5 timesRepeat: [ firstMonth := firstMonth previous ]
]

{ #category : 'private' }
FSDemoData >> spend: aNumber on: anIndex day: aDay in: aCategory from: anAccount [

	self add: (FSExpense
		 on: (self dayOfMonth: anIndex day: aDay)
		 account: anAccount
		 amount: (FSMoney bob: aNumber)
		 category: aCategory)
]
