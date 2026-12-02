"
I am a loan in bolivianos paid with a fixed monthly payment (French system). My rate can change from one month to the next (rateOfMonth answers the annual rate of a month); the payment is then recomputed for the balance and the months left.

Interest is the balance times the annual rate / 12. Interest, payments and insurance are rounded to the cent every month; the last payment pays off what is left. Insurance is added to the payment: desgravamen on the balance still owed, property insurance on the appraised value.
"
Class {
	#name : 'FSLoan',
	#superclass : 'Object',
	#instVars : [
		'principal',
		'months',
		'rateOfMonth',
		'desgravamenRate',
		'propertyInsuranceRate',
		'appraisal',
		'schedule'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'instance creation' }
FSLoan class >> principal: aMoney months: anInteger rateOfMonth: aBlock [
	"aBlock answers the annual rate of a month, the first month being 1"

	^ self new setPrincipal: aMoney months: anInteger rateOfMonth: aBlock
]

{ #category : 'private' }
FSLoan >> computeSchedule [

	| balance payment payments |
	balance := principal.
	payment := self paymentOf: balance at: (rateOfMonth value: 1) / 12 over: months.
	payments := OrderedCollection new.
	1 to: months do: [ :month |
		| annualRate interest insurance paidBack |
		annualRate := rateOfMonth value: month.
		(month > 1 and: [ annualRate ~= (rateOfMonth value: month - 1) ]) ifTrue: [
			payment := self paymentOf: balance at: annualRate / 12 over: months - month + 1 ].
		interest := (balance * (annualRate / 12)) roundedToCents.
		insurance := (balance * (desgravamenRate / 12)) roundedToCents + (appraisal * (propertyInsuranceRate / 12)) roundedToCents.
		paidBack := month = months
			            ifTrue: [ balance ]
			            ifFalse: [ payment - interest ].
		balance := balance - paidBack.
		payments add: (FSLoanPayment
			 month: month
			 annualRate: annualRate
			 interest: interest
			 principal: paidBack
			 insurance: insurance
			 balance: balance) ].
	^ payments asArray
]

{ #category : 'insurance' }
FSLoan >> desgravamen: aYearlyRate [
	"Life cover, charged every month on the balance still owed"

	desgravamenRate := aYearlyRate.
	schedule := nil
]

{ #category : 'analysis' }
FSLoan >> firstPayment [

	^ self schedule first total
]

{ #category : 'analysis' }
FSLoan >> highestPayment [

	^ self schedule inject: self schedule first total into: [ :highest :each | highest max: each total ]
]

{ #category : 'accessing' }
FSLoan >> months [

	^ months
]

{ #category : 'private' }
FSLoan >> paymentOf: aBalance at: aMonthlyRate over: aNumberOfMonths [
	"The fixed payment that pays aBalance back in aNumberOfMonths, interest included"

	aMonthlyRate isZero ifTrue: [ ^ (aBalance / aNumberOfMonths) roundedToCents ].
	^ (aBalance * aMonthlyRate / (1 - (1 + aMonthlyRate raisedTo: aNumberOfMonths negated))) roundedToCents
]

{ #category : 'accessing' }
FSLoan >> principal [

	^ principal
]

{ #category : 'insurance' }
FSLoan >> propertyInsurance: aYearlyRate on: anAppraisal [
	"Home insurance, charged every month on the appraised value"

	propertyInsuranceRate := aYearlyRate.
	appraisal := anAppraisal.
	schedule := nil
]

{ #category : 'schedule' }
FSLoan >> schedule [
	"Answer the payment of every month, the first one first"

	schedule ifNotNil: [ ^ schedule ].
	^ schedule := self computeSchedule
]

{ #category : 'initialization' }
FSLoan >> setPrincipal: aMoney months: anInteger rateOfMonth: aBlock [

	principal := aMoney.
	months := anInteger.
	rateOfMonth := aBlock.
	desgravamenRate := 0.
	propertyInsuranceRate := 0.
	appraisal := FSMoney zero: aMoney currency
]

{ #category : 'private' }
FSLoan >> sumOf: aBlock [

	^ self schedule inject: (FSMoney zero: principal currency) into: [ :sum :each | sum + (aBlock value: each) ]
]

{ #category : 'analysis' }
FSLoan >> totalInsurance [

	^ self sumOf: [ :each | each insurance ]
]

{ #category : 'analysis' }
FSLoan >> totalInterest [

	^ self sumOf: [ :each | each interest ]
]

{ #category : 'analysis' }
FSLoan >> totalPaid [

	^ self sumOf: [ :each | each total ]
]
