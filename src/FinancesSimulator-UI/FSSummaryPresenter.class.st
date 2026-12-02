"
I am the Summary page: what the user owns, this month's savings, the average spend, what the bank kept, the emergency fund, the apartment goal, the projections and the most expensive months.
"
Class {
	#name : 'FSSummaryPresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'netWorthLabel',
		'thisMonthLabel',
		'averageSpendLabel',
		'bankCutLabel',
		'emergencyFundLabel',
		'emergencyFundBar',
		'apartmentLabel',
		'apartmentBar',
		'projectionsTable',
		'monthsTable'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'descriptions' }
FSSummaryPresenter >> apartmentDescription [

	^ self describe: [
		  | goal |
		  goal := finances apartmentGoal.
		  goal saved printString , ' of ' , goal goal printString , ' · ' , (self reachDescriptionOf: goal) ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> apartmentProgress [

	^ apartmentBar value
]

{ #category : 'accessing' }
FSSummaryPresenter >> apartmentText [

	^ apartmentLabel label
]

{ #category : 'descriptions' }
FSSummaryPresenter >> averageSpendDescription [

	| months |
	months := finances averagedMonths.
	months ifEmpty: [ ^ 'No complete month yet' ].
	^ self describe: [
		  finances averageMonthlySpend printString , ' a month (' , (self monthNameOf: months first) , ' to '
		  , (self monthNameOf: months last) , ')' ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> averageSpendText [

	^ averageSpendLabel label
]

{ #category : 'descriptions' }
FSSummaryPresenter >> bankCutDescription [

	| year |
	year := finances today year.
	^ finances totalBankCut printString , ' in total · ' , (finances bankCutIn: year) printString , ' in ' , year printString
]

{ #category : 'accessing' }
FSSummaryPresenter >> bankCutText [

	^ bankCutLabel label
]

{ #category : 'layout' }
FSSummaryPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 12;
		  spacing: 14;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 24;
			   add: (self card: 'Net worth' with: netWorthLabel);
			   add: (self card: 'The bank kept' with: bankCutLabel);
			   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 24;
			   add: (self card: 'This month' with: thisMonthLabel);
			   add: (self card: 'Average spend' with: averageSpendLabel);
			   yourself)
		  expand: false;
		  add: (self card: 'Emergency fund' with: emergencyFundLabel) expand: false;
		  add: emergencyFundBar expand: false;
		  add: (self card: 'Apartment' with: apartmentLabel) expand: false;
		  add: apartmentBar expand: false;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 12;
			   add: projectionsTable;
			   add: monthsTable;
			   yourself);
		  yourself
]

{ #category : 'descriptions' }
FSSummaryPresenter >> emergencyFundDescription [

	^ self describe: [
		  | fund |
		  fund := finances emergencyFund.
		  fund saved printString , ' of ' , fund target printString , ' (' , finances settings emergencyFundMonths printString
		  , ' months of spend) · ' , (fund isComplete
			   ifTrue: [ 'complete' ]
			   ifFalse: [ fund missing printString , ' missing' ]) ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> emergencyFundProgress [

	^ emergencyFundBar value
]

{ #category : 'accessing' }
FSSummaryPresenter >> emergencyFundText [

	^ emergencyFundLabel label
]

{ #category : 'accessing' }
FSSummaryPresenter >> expensiveMonthRows [

	^ monthsTable items
]

{ #category : 'initialization' }
FSSummaryPresenter >> initializePresenters [

	netWorthLabel := self newValueLabel.
	thisMonthLabel := self newValueLabel.
	averageSpendLabel := self newValueLabel.
	bankCutLabel := self newValueLabel.
	emergencyFundLabel := self newValueLabel.
	emergencyFundBar := self newProgressBar.
	apartmentLabel := self newValueLabel.
	apartmentBar := self newProgressBar.
	projectionsTable := self newTable
		                    addColumn: (SpStringTableColumn title: 'Projection on' evaluated: [ :each | each date yyyymmdd ]);
		                    addColumn: (SpStringTableColumn title: 'Net worth' evaluated: [ :each | each netWorth printString ]);
		                    addColumn: (SpStringTableColumn title: 'Payments' evaluated: [ :each | each income printString ]);
		                    addColumn: (SpStringTableColumn title: 'Taxes' evaluated: [ :each | each taxes printString ]);
		                    addColumn: (SpStringTableColumn title: 'Spend' evaluated: [ :each | each expenses printString ]);
		                    yourself.
	monthsTable := self newTable
		               addColumn: (SpStringTableColumn title: 'Month' evaluated: [ :each | self monthNameOf: each key ]);
		               addColumn: (SpStringTableColumn title: 'Living expenses' evaluated: [ :each | each value printString ]);
		               yourself
]

{ #category : 'descriptions' }
FSSummaryPresenter >> netWorthDescription [

	^ self describe: [ (finances netWorthIn: FSCurrency bob) printString , ' · ' , (finances netWorthIn: FSCurrency usd) printString ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> netWorthText [

	^ netWorthLabel label
]

{ #category : 'private' }
FSSummaryPresenter >> progressOf: aBlock [
	"The labels say why when a rate is missing; the bar then stays empty"

	^ aBlock
		  on: FSMissingRate
		  do: [ 0 ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> projectionRows [

	^ projectionsTable items
]

{ #category : 'descriptions' }
FSSummaryPresenter >> reachDescriptionOf: aGoalProgress [

	aGoalProgress isReached ifTrue: [ ^ 'reached' ].
	aGoalProgress isReachable ifFalse: [ ^ aGoalProgress missing printString , ' missing · not reachable at the current pace' ].
	^ aGoalProgress missing printString , ' missing · about ' , aGoalProgress monthsToReach printString , ' months ('
	  , (aGoalProgress yearsToReach printShowingDecimalPlaces: 1) , ' years) at ' , aGoalProgress monthlyPace printString
	  , ' a month'
]

{ #category : 'updating' }
FSSummaryPresenter >> refresh [

	netWorthLabel label: self netWorthDescription.
	thisMonthLabel label: self thisMonthDescription.
	averageSpendLabel label: self averageSpendDescription.
	bankCutLabel label: self bankCutDescription.
	emergencyFundLabel label: self emergencyFundDescription.
	emergencyFundBar fixedAt: (self progressOf: [ finances emergencyFund progress ]).
	apartmentLabel label: self apartmentDescription.
	apartmentBar fixedAt: (self progressOf: [ finances apartmentGoal progress ]).
	projectionsTable items: ([ finances projections ]
		 on: FSMissingRate
		 do: [ #(  ) ]).
	monthsTable items: (finances monthsByLivingExpenses collect: [ :each | each -> (finances livingExpensesIn: each) ])
]

{ #category : 'descriptions' }
FSSummaryPresenter >> thisMonthDescription [

	| month |
	month := finances today month.
	^ self describe: [
		  (self monthNameOf: month) , ': income ' , (finances incomeIn: month) printString , ' · expenses '
		  , (finances expensesIn: month) printString , ' · savings ' , (finances savingsIn: month) printString ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> thisMonthText [

	^ thisMonthLabel label
]
