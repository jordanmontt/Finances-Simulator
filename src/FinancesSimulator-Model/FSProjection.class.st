"
I am the net worth expected on a future date, each currency apart (FSMoneyBag): today's net worth, plus the planned payments until then, minus their taxes and the expected spend.
"
Class {
	#name : 'FSProjection',
	#superclass : 'Object',
	#instVars : [
		'date',
		'startingNetWorth',
		'income',
		'taxes',
		'expenses'
	],
	#category : 'FinancesSimulator-Model-Planning',
	#package : 'FinancesSimulator-Model',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
FSProjection class >> on: aDate startingNetWorth: aMoney income: incomeMoney taxes: taxMoney expenses: expenseMoney [

	^ self new
		  setDate: aDate
		  startingNetWorth: aMoney
		  income: incomeMoney
		  taxes: taxMoney
		  expenses: expenseMoney
]

{ #category : 'accessing' }
FSProjection >> change [

	^ self netWorth - startingNetWorth
]

{ #category : 'accessing' }
FSProjection >> date [

	^ date
]

{ #category : 'accessing' }
FSProjection >> expenses [

	^ expenses
]

{ #category : 'accessing' }
FSProjection >> income [

	^ income
]

{ #category : 'accessing' }
FSProjection >> netWorth [

	^ startingNetWorth + income - taxes - expenses
]

{ #category : 'initialization' }
FSProjection >> setDate: aDate startingNetWorth: aMoney income: incomeMoney taxes: taxMoney expenses: expenseMoney [

	date := aDate.
	startingNetWorth := aMoney.
	income := incomeMoney.
	taxes := taxMoney.
	expenses := expenseMoney
]

{ #category : 'accessing' }
FSProjection >> startingNetWorth [

	^ startingNetWorth
]

{ #category : 'accessing' }
FSProjection >> taxes [

	^ taxes
]
