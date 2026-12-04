"
I am the progress towards a saving goal, such as the apartment: the goal, what is saved for it, and the expected savings per month. From them I tell what is missing and how many months reaching it takes at that pace. Savings in other currencies than the goal's count converted: my estimate is the net worth in the goal's currency, with the rates it took.
"
Class {
	#name : 'FSGoalProgress',
	#superclass : 'Object',
	#instVars : [
		'goal',
		'saved',
		'monthlyPace',
		'estimate'
	],
	#category : 'FinancesSimulator-Model-Planning',
	#package : 'FinancesSimulator-Model',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
FSGoalProgress class >> goal: aMoney saved: savedMoney monthlyPace: paceMoney estimate: anEstimate [

	^ self new
		  setGoal: aMoney
		  saved: savedMoney
		  monthlyPace: paceMoney
		  estimate: anEstimate
]

{ #category : 'accessing' }
FSGoalProgress >> estimate [

	^ estimate
]

{ #category : 'accessing' }
FSGoalProgress >> goal [

	^ goal
]

{ #category : 'testing' }
FSGoalProgress >> isReachable [
	"Answer whether saving at the monthly pace ever reaches the goal"

	^ self isReached or: [ monthlyPace isPositive ]
]

{ #category : 'testing' }
FSGoalProgress >> isReached [

	^ self missing isZero
]

{ #category : 'accessing' }
FSGoalProgress >> missing [

	^ goal - saved max: (FSMoney zero: goal currency)
]

{ #category : 'accessing' }
FSGoalProgress >> monthlyPace [

	^ monthlyPace
]

{ #category : 'accessing' }
FSGoalProgress >> monthsToReach [

	self isReachable ifFalse: [ self error: 'The goal is not reachable without saving every month' ].
	^ (self missing amount / monthlyPace amount) ceiling
]

{ #category : 'accessing' }
FSGoalProgress >> progress [
	"Answer the part of the goal that is saved, from 0 to 1"

	^ (saved ratioTo: goal) min: 1
]

{ #category : 'accessing' }
FSGoalProgress >> saved [

	^ saved
]

{ #category : 'initialization' }
FSGoalProgress >> setGoal: aMoney saved: savedMoney monthlyPace: paceMoney estimate: anEstimate [

	goal := aMoney.
	saved := savedMoney.
	monthlyPace := paceMoney.
	estimate := anEstimate
]

{ #category : 'accessing' }
FSGoalProgress >> yearsToReach [

	^ self monthsToReach / 12
]
