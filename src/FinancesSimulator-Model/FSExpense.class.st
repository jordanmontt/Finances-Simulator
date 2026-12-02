"
I am an income or an expense of Money Manager. An income adds my amount to my account, an expense takes it away.
"
Class {
	#name : 'FSExpense',
	#superclass : 'FSCategorizedMovement',
	#category : 'FinancesSimulator-Model-Movements',
	#package : 'FinancesSimulator-Model',
	#tag : 'Movements'
}

{ #category : 'testing' }
FSExpense >> isExpense [

	^ true
]

{ #category : 'balances' }
FSExpense >> signedAmount [

	^ amount negated
]

{ #category : 'accessing' }
FSExpense >> typeName [

	^ 'Expense'
]
