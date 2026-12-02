"
I test FSLoan. The expected numbers come from an independent reference written in Python with exact fractions and the same rounding (to the cent, half away from zero).
"
Class {
	#name : 'FSLoanTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Model-Tests-Loans',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Loans'
}

{ #category : 'helpers' }
FSLoanTest >> loanOf: aNumber months: months rateOfMonth: aBlock [

	^ FSLoan principal: (FSMoney bob: aNumber) months: months rateOfMonth: aBlock
]

{ #category : 'tests' }
FSLoanTest >> testFixedRatePayment [

	| loan |
	loan := self loanOf: 100000 months: 12 rateOfMonth: [ :month | 6 / 100 ].
	self assert: loan schedule size equals: 12.
	self assert: loan firstPayment equals: (FSMoney bob: 8606.64s2).
	self assert: loan totalInterest equals: (FSMoney bob: 3279.73s2).
	self assert: loan schedule last balance isZero
]

{ #category : 'tests' }
FSLoanTest >> testInsuranceIsAddedToThePayment [

	| loan |
	loan := self loanOf: 100000 months: 12 rateOfMonth: [ :month | 6 / 100 ].
	loan
		desgravamen: 12 / 1000;
		propertyInsurance: 235 / 100000 on: (FSMoney bob: 500000).
	self assert: loan schedule first insurance equals: (FSMoney bob: 197.92s2).
	self assert: loan schedule second insurance equals: (FSMoney bob: 189.81s2).
	self assert: loan firstPayment equals: (FSMoney bob: 8804.56s2).
	self assert: loan totalInsurance equals: (FSMoney bob: 1830.99s2).
	self assert: loan totalPaid equals: (FSMoney bob: 105110.72s2)
]

{ #category : 'tests' }
FSLoanTest >> testLastPaymentPaysOffWhatIsLeft [

	| loan |
	loan := self loanOf: 100000 months: 12 rateOfMonth: [ :month | 6 / 100 ].
	self assert: loan schedule last total equals: (FSMoney bob: 8606.69s2).
	self assert: loan highestPayment equals: (FSMoney bob: 8606.69s2).
	self assert: (loan schedule inject: (FSMoney bob: 0) into: [ :sum :each | sum + each principal ]) equals: (FSMoney bob: 100000)
]

{ #category : 'tests' }
FSLoanTest >> testRateChangeRecomputesThePayment [

	| loan |
	loan := self loanOf: 100000 months: 24 rateOfMonth: [ :month |
		        month <= 12
			        ifTrue: [ 12 / 100 ]
			        ifFalse: [ 16 / 100 ] ].
	self assert: (loan schedule at: 12) total equals: (FSMoney bob: 4707.35s2).
	self assert: (loan schedule at: 13) annualRate equals: 16 / 100.
	self assert: (loan schedule at: 13) total equals: (FSMoney bob: 4807.06s2).
	self assert: loan totalInterest equals: (FSMoney bob: 14172.93s2).
	self assert: loan schedule last balance isZero
]
