"
I am a bank's invoice for buying foreign currency from the user (""Compra Moneda Extranjera""): on my date the bank took foreignAmount and paid total bolivianos at bankRate, while the official rate was officialRate.

The bank's cut is what the user would have got at the official rate minus what they got. I am the detail of an income already imported from Money Manager, not an income of my own.
"
Class {
	#name : 'FSBankConversion',
	#superclass : 'Object',
	#instVars : [
		'date',
		'foreignAmount',
		'officialRate',
		'bankRate',
		'total',
		'discounts'
	],
	#category : 'FinancesSimulator-Model-Exchange',
	#package : 'FinancesSimulator-Model',
	#tag : 'Exchange'
}

{ #category : 'instance creation' }
FSBankConversion class >> on: aDate foreignAmount: aMoney officialRate: aNumber bankRate: anotherNumber total: bolivianos discounts: discountBolivianos [

	^ self new
		  setDate: aDate
		  foreignAmount: aMoney
		  officialRate: aNumber
		  bankRate: anotherNumber
		  total: bolivianos
		  discounts: discountBolivianos
]

{ #category : 'analysis' }
FSBankConversion >> bankCut [

	^ self officialValue - total
]

{ #category : 'analysis' }
FSBankConversion >> bankCutRatio [

	^ self bankCut ratioTo: self officialValue
]

{ #category : 'accessing' }
FSBankConversion >> bankRate [

	^ bankRate
]

{ #category : 'accessing' }
FSBankConversion >> currency [

	^ foreignAmount currency
]

{ #category : 'accessing' }
FSBankConversion >> date [

	^ date
]

{ #category : 'accessing' }
FSBankConversion >> discounts [

	^ discounts
]

{ #category : 'analysis' }
FSBankConversion >> effectiveRate [
	"Answer how many bolivianos the user got per unit of foreign currency"

	^ total amount / foreignAmount amount
]

{ #category : 'analysis' }
FSBankConversion >> expectedTotal [
	"Answer what the bank should have paid: the foreign amount at the bank rate, less the discounts"

	^ (FSMoney bob: foreignAmount amount * bankRate) - discounts
]

{ #category : 'accessing' }
FSBankConversion >> foreignAmount [

	^ foreignAmount
]

{ #category : 'testing' }
FSBankConversion >> isConsistent [
	"Answer whether the total is the foreign amount at the bank rate, less the discounts, to the cent"

	^ (self expectedTotal - total) amount abs <= (1 / 100)
]

{ #category : 'testing' }
FSBankConversion >> matches: aMovement [

	^ aMovement isIncome and: [ aMovement date = date and: [ aMovement amount = total ] ]
]

{ #category : 'accessing' }
FSBankConversion >> officialRate [

	^ officialRate
]

{ #category : 'converting' }
FSBankConversion >> officialRateEntry [

	^ FSRate
		  on: date
		  from: foreignAmount currency
		  to: FSCurrency bob
		  value: officialRate
]

{ #category : 'analysis' }
FSBankConversion >> officialValue [

	^ FSMoney bob: foreignAmount amount * officialRate
]

{ #category : 'initialization' }
FSBankConversion >> setDate: aDate foreignAmount: aMoney officialRate: aNumber bankRate: anotherNumber total: bolivianos discounts: discountBolivianos [

	date := aDate.
	foreignAmount := aMoney.
	officialRate := aNumber.
	bankRate := anotherNumber.
	total := bolivianos.
	discounts := discountBolivianos
]

{ #category : 'accessing' }
FSBankConversion >> total [

	^ total
]
