"
I am an income or an expense of Money Manager. An income adds my amount to my account, an expense takes it away.
"
Class {
	#name : 'FSIncome',
	#superclass : 'FSCategorizedMovement',
	#category : 'FinancesSimulator-Model-Movements',
	#package : 'FinancesSimulator-Model',
	#tag : 'Movements'
}

{ #category : 'testing' }
FSIncome >> isIncome [

	^ true
]

{ #category : 'balances' }
FSIncome >> signedAmount [

	^ amount
]

{ #category : 'accessing' }
FSIncome >> typeName [

	^ 'Income'
]
