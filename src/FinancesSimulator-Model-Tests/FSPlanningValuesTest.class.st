"
I test the values FSFinances answers for planning: FSGoalProgress, FSEmergencyFund, FSProjection, and the default FSSettings.
"
Class {
	#name : 'FSPlanningValuesTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Model-Tests-Planning',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Planning'
}

{ #category : 'tests' }
FSPlanningValuesTest >> testDefaultSettings [

	| settings |
	settings := FSSettings new.
	self assert: (settings isTaxCategory: 'Impuestos').
	self assert: (settings isTaxCategory: 'impuesto').
	self deny: (settings isTaxCategory: 'Food').
	self assert: settings emergencyFundMonths equals: 6.
	self assert: settings apartmentGoal equals: (FSMoney usd: 80000).
	self assert: settings maximumTaxRate equals: 1 / 4.
	self assert: (settings isAdaptation: (Month year: 2026 month: 10)).
	self deny: (settings isAdaptation: (Month year: 2026 month: 11)).
	self assert: settings projectionDates equals: {
		(Date year: 2026 month: 12 day: 31).
		(Date year: 2027 month: 10 day: 31) }
]

{ #category : 'tests' }
FSPlanningValuesTest >> testEmergencyFundProgress [

	| fund |
	fund := FSEmergencyFund target: (FSMoney bob: 18000) saved: (FSMoney bob: 4500) estimate: (self unconverted: (FSMoney bob: 4500)).
	self assert: fund progress equals: 1 / 4.
	self assert: fund missing equals: (FSMoney bob: 13500).
	self deny: fund isComplete
]

{ #category : 'tests' }
FSPlanningValuesTest >> testEmergencyFundWithoutTargetIsComplete [

	| fund |
	fund := FSEmergencyFund target: (FSMoney bob: 0) saved: (FSMoney bob: 0) estimate: (self unconverted: (FSMoney bob: 0)).
	self assert: fund progress equals: 1.
	self assert: fund isComplete
]

{ #category : 'tests' }
FSPlanningValuesTest >> testGoalMissingAndMonthsToReach [

	| progress |
	progress := FSGoalProgress
		            goal: (FSMoney usd: 80000)
		            saved: (FSMoney usd: 30000)
		            monthlyPace: (FSMoney usd: 1500)
		            estimate: (self unconverted: (FSMoney usd: 30000)).
	self assert: progress missing equals: (FSMoney usd: 50000).
	self assert: progress monthsToReach equals: 34.
	self assert: progress yearsToReach equals: 34 / 12.
	self assert: progress progress equals: 3 / 8.
	self deny: progress isReached
]

{ #category : 'tests' }
FSPlanningValuesTest >> testGoalWithoutSavingIsNotReachable [

	| progress |
	progress := FSGoalProgress
		            goal: (FSMoney usd: 80000)
		            saved: (FSMoney usd: 30000)
		            monthlyPace: (FSMoney usd: -10)
		            estimate: (self unconverted: (FSMoney usd: 30000)).
	self deny: progress isReachable.
	self should: [ progress monthsToReach ] raise: Error
]

{ #category : 'tests' }
FSPlanningValuesTest >> testProjectionNetWorthAndChange [

	| projection |
	projection := FSProjection
		              on: (Date year: 2027 month: 10 day: 31)
		              startingNetWorth: (FSMoney bob: 100)
		              income: (FSMoney bob: 1000)
		              taxes: (FSMoney bob: 250)
		              expenses: (FSMoney bob: 300).
	self assert: projection netWorth equals: (FSMoney bob: 550).
	self assert: projection change equals: (FSMoney bob: 450)
]

{ #category : 'tests' }
FSPlanningValuesTest >> testReachedGoal [

	| progress |
	progress := FSGoalProgress
		            goal: (FSMoney usd: 80000)
		            saved: (FSMoney usd: 90000)
		            monthlyPace: (FSMoney usd: -10)
		            estimate: (self unconverted: (FSMoney usd: 90000)).
	self assert: progress isReached.
	self assert: progress isReachable.
	self assert: progress missing isZero.
	self assert: progress monthsToReach equals: 0.
	self assert: progress progress equals: 1
]

{ #category : 'tests' }
FSPlanningValuesTest >> testSettingsKeepTaxCategoriesInLowercaseAndDatesSorted [

	| settings |
	settings := FSSettings new.
	settings taxCategories: #( 'IVA' 'Impuestos' ).
	self assert: settings taxCategories equals: #( 'iva' 'impuestos' ).
	settings projectionDates: {
		(Date year: 2027 month: 10 day: 31).
		(Date year: 2026 month: 12 day: 31) }.
	self assert: settings projectionDates first equals: (Date year: 2026 month: 12 day: 31)
]

{ #category : 'running' }
FSPlanningValuesTest >> unconverted: aMoney [

	^ FSEstimate money: aMoney rates: #(  )
]
