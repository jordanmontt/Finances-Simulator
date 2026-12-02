"
I test the Loan page.
"
Class {
	#name : 'FSLoanPresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'loan'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSLoanPresenterTest >> setUp [

	super setUp.
	loan := self presenterOn: FSLoanPresenter
]

{ #category : 'helpers' }
FSLoanPresenterTest >> simulateWithIncome: anIncome [

	loan typePrice: '80000' downPayment: '20000' income: anIncome.
	loan selectTermNamed: '10 years'.
	loan pressSimulate
]

{ #category : 'tests' }
FSLoanPresenterTest >> testChangingTheTermSimulatesAgain [

	self simulateWithIncome: '30000'.
	loan selectTermNamed: '20 years'.
	self assert: (loan rows allSatisfy: [ :each | each years = 20 ])
]

{ #category : 'tests' }
FSLoanPresenterTest >> testEverySourceIsShown [

	| sources |
	sources := loan sourcesText.
	self assert: (sources includesSubstring:
		 'TRE: https://www.bcb.gob.bo/webdocs/tasas_interes/otras_tasas/NUEVA%20TRE%20GESTION-2026.pdf (checked 2026-12-02)').
	self assert: (sources includesSubstring:
		 'TRE ceiling (8.00 %, the low end of what new term deposits pay): https://www.bcb.gob.bo/webdocs/tasas_interes/PUBLICACION%202026%2011%2016%20TASAS%20ACT%20Y%20PAS.xlsx (checked 2026-12-02)').
	self assert:
		(sources includesSubstring: 'BISA: https://sjoven.bisa.com/assets/upload/files/TARIFARIO%20ACTUALIZADO.pdf (checked 2026-12-02)').
	self assert: (sources includesSubstring: 'Banco Ganadero: ').
	self assert: (sources includesSubstring: 'Social housing rules: ')
]

{ #category : 'tests' }
FSLoanPresenterTest >> testInvalidInputShowsWhy [

	loan typePrice: 'a lot' downPayment: '20000' income: '30000'.
	loan pressSimulate.
	self assert: loan messageText equals: '"a lot" is not a number'.
	self assert: loan rows isEmpty
]

{ #category : 'tests' }
FSLoanPresenterTest >> testNoScenariosWithoutIncome [

	self assert: loan rows isEmpty.
	self assert: loan messageText equals: 'Type the monthly income, in bolivianos'
]

{ #category : 'tests' }
FSLoanPresenterTest >> testOneRowPerScenario [

	self simulateWithIncome: '30000'.
	self assert: loan rows size equals: 15.
	self
		assert: (loan cellsOf: loan rows first)
		equals: #( 'BISA' 'Social housing' 'Fixed 6.00 %' '8,871.80 BOB' '8,871.80 BOB' '238,419.74 BOB' '' ).
	self assert: loan messageText equals: ''
]

{ #category : 'tests' }
FSLoanPresenterTest >> testPriceAndDownPaymentStartFromThePlan [

	self assert: loan inputTexts equals: #( '80000.00' '10623.88' '' )
]

{ #category : 'tests' }
FSLoanPresenterTest >> testTheHomeIsDescribed [

	self simulateWithIncome: '30000'.
	self
		assert: loan homeText
		equals: 'You borrow 717,600.00 BOB · the home is worth 956,800.00 BOB, 282,613 UFV: social housing at 6.00 %'
]

{ #category : 'tests' }
FSLoanPresenterTest >> testTooExpensiveForSocialHousingIsSaid [

	loan typePrice: '120000' downPayment: '20000' income: '30000'.
	loan pressSimulate.
	self
		assert: loan homeText
		equals:
		'You borrow 1,196,000.00 BOB · the home is worth 1,435,200.00 BOB, 423,919 UFV: too expensive for social housing (at most 400,000 UFV)'
]

{ #category : 'tests' }
FSLoanPresenterTest >> testWarningsAreShown [

	self simulateWithIncome: '20000'.
	self assert: (loan cellsOf: loan rows first) last equals: 'Needs an income of 25,284.63 BOB a month (2.85 times the payment)'
]
