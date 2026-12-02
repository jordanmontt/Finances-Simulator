"
I am one month of a loan's schedule: the annual rate that month, the interest, the principal paid back, the insurance, and the balance left after paying.
"
Class {
	#name : 'FSLoanPayment',
	#superclass : 'Object',
	#instVars : [
		'month',
		'annualRate',
		'interest',
		'principal',
		'insurance',
		'balance'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'instance creation' }
FSLoanPayment class >> month: aMonth annualRate: aRate interest: anInterest principal: aPrincipal insurance: anInsurance balance: aBalance [

	^ self new
		  setMonth: aMonth
		  annualRate: aRate
		  interest: anInterest
		  principal: aPrincipal
		  insurance: anInsurance
		  balance: aBalance
]

{ #category : 'accessing' }
FSLoanPayment >> annualRate [

	^ annualRate
]

{ #category : 'accessing' }
FSLoanPayment >> balance [
	"What is still owed after this payment"

	^ balance
]

{ #category : 'accessing' }
FSLoanPayment >> insurance [

	^ insurance
]

{ #category : 'accessing' }
FSLoanPayment >> interest [

	^ interest
]

{ #category : 'accessing' }
FSLoanPayment >> month [

	^ month
]

{ #category : 'accessing' }
FSLoanPayment >> principal [

	^ principal
]

{ #category : 'initialization' }
FSLoanPayment >> setMonth: aMonth annualRate: aRate interest: anInterest principal: aPrincipal insurance: anInsurance balance: aBalance [

	month := aMonth.
	annualRate := aRate.
	interest := anInterest.
	principal := aPrincipal.
	insurance := anInsurance.
	balance := aBalance
]

{ #category : 'accessing' }
FSLoanPayment >> total [
	"What is paid this month"

	^ interest + principal + insurance
]
