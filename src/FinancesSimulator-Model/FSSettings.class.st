"
I hold the choices the user can change: which Money Manager categories are taxes, how many months of spend the emergency fund covers, the apartment goal, the tax rate assumed for future invoiced payments, the months left out of averages because they were for settling in, and the dates the projection looks at.
"
Class {
	#name : 'FSSettings',
	#superclass : 'Object',
	#instVars : [
		'taxCategories',
		'emergencyFundMonths',
		'apartmentGoal',
		'maximumTaxRate',
		'adaptationMonths',
		'projectionDates'
	],
	#category : 'FinancesSimulator-Model-Core',
	#package : 'FinancesSimulator-Model',
	#tag : 'Core'
}

{ #category : 'accessing' }
FSSettings >> adaptationMonths [

	^ adaptationMonths
]

{ #category : 'accessing' }
FSSettings >> adaptationMonths: aCollectionOfMonths [

	adaptationMonths := aCollectionOfMonths asArray
]

{ #category : 'accessing' }
FSSettings >> apartmentGoal [

	^ apartmentGoal
]

{ #category : 'accessing' }
FSSettings >> apartmentGoal: aMoney [

	apartmentGoal := aMoney
]

{ #category : 'accessing' }
FSSettings >> emergencyFundMonths [

	^ emergencyFundMonths
]

{ #category : 'accessing' }
FSSettings >> emergencyFundMonths: anInteger [

	emergencyFundMonths := anInteger
]

{ #category : 'initialization' }
FSSettings >> initialize [

	super initialize.
	taxCategories := #( 'impuesto' 'impuestos' ).
	emergencyFundMonths := 6.
	apartmentGoal := FSMoney usd: 80000.
	maximumTaxRate := 1 / 4.
	adaptationMonths := { (Month year: 2026 month: 10) }.
	projectionDates := {
		                   (Date year: 2026 month: 12 day: 31).
		                   (Date year: 2027 month: 10 day: 31) }
]

{ #category : 'testing' }
FSSettings >> isAdaptation: aMonth [

	^ adaptationMonths includes: aMonth
]

{ #category : 'testing' }
FSSettings >> isTaxCategory: aString [

	^ taxCategories includes: aString asLowercase
]

{ #category : 'accessing' }
FSSettings >> maximumTaxRate [

	^ maximumTaxRate
]

{ #category : 'accessing' }
FSSettings >> maximumTaxRate: aNumber [

	maximumTaxRate := aNumber
]

{ #category : 'accessing' }
FSSettings >> projectionDates [

	^ projectionDates
]

{ #category : 'accessing' }
FSSettings >> projectionDates: aCollectionOfDates [

	projectionDates := aCollectionOfDates asArray sorted
]

{ #category : 'accessing' }
FSSettings >> taxCategories [

	^ taxCategories
]

{ #category : 'accessing' }
FSSettings >> taxCategories: aCollectionOfStrings [

	taxCategories := aCollectionOfStrings collect: [ :each | each asLowercase ] as: Array
]
