"
I am the Summary page. At the top, four tiles: what the user owns, what they saved this month, their average monthly spending and what the bank kept. Then the two goals, the emergency fund and the apartment, with how far they are. At the bottom, what they will have on the projection dates still to come, and the months that cost the most.
"
Class {
	#name : 'FSSummaryPresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'monthsTable',
		'cards',
		'emergencyFundGoal',
		'apartmentGoal',
		'projectionCards',
		'projectionsRow',
		'projectionsNoteLabel'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'accessing' }
FSSummaryPresenter >> apartmentDetail [

	^ apartmentGoal detailText
]

{ #category : 'accessing' }
FSSummaryPresenter >> apartmentForecast [

	^ apartmentGoal forecastText
]

{ #category : 'accessing' }
FSSummaryPresenter >> apartmentProgress [

	^ apartmentGoal progress
]

{ #category : 'accessing' }
FSSummaryPresenter >> apartmentStatus [

	^ apartmentGoal statusText
]

{ #category : 'accessing' }
FSSummaryPresenter >> cardCaptions [

	^ cards collect: [ :each | each captionText ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> cardDetails [

	^ cards collect: [ :each | each detailText ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> cardValues [

	^ cards collect: [ :each | each valueText ]
]

{ #category : 'layout' }
FSSummaryPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 16;
		  spacing: 20;
		  add: (cards
			   inject: (SpBoxLayout newLeftToRight
				    spacing: 12;
				    yourself)
			   into: [ :row :each |
				   row add: each.
				   row ])
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 32;
			   add: emergencyFundGoal;
			   add: apartmentGoal;
			   yourself)
		  expand: false;
		  add: (SpBoxLayout newTopToBottom
			   spacing: 4;
			   add: (self headingLabel: 'What you will have') expand: false;
			   add: (self detailLabel:
				    'Your net worth on each projection date: today''s, plus the contract payments still to come at the bank''s rate, less their taxes and the spending expected until then')
			   expand: false;
			   yourself)
		  expand: false;
		  add: projectionsRow expand: false;
		  add: (self section: 'Most expensive months' explained: 'Living expenses, taxes left out' with: monthsTable);
		  yourself
]

{ #category : 'accessing' }
FSSummaryPresenter >> emergencyFundDetail [

	^ emergencyFundGoal detailText
]

{ #category : 'accessing' }
FSSummaryPresenter >> emergencyFundForecast [

	^ emergencyFundGoal forecastText
]

{ #category : 'accessing' }
FSSummaryPresenter >> emergencyFundProgress [

	^ emergencyFundGoal progress
]

{ #category : 'accessing' }
FSSummaryPresenter >> emergencyFundStatus [

	^ emergencyFundGoal statusText
]

{ #category : 'accessing' }
FSSummaryPresenter >> expensiveMonthRows [

	^ monthsTable items
]

{ #category : 'descriptions' }
FSSummaryPresenter >> forecastOf: aGoalProgress [

	aGoalProgress isReached ifTrue: [ ^ '' ].
	aGoalProgress isReachable ifFalse: [ ^ 'Not reachable at the current pace' ].
	^ 'About ' , aGoalProgress monthsToReach printString , ' months (' , (aGoalProgress yearsToReach printShowingDecimalPlaces: 1)
	  , ' years) at ' , aGoalProgress monthlyPace wholeString , ' a month'
]

{ #category : 'initialization' }
FSSummaryPresenter >> initializePresenters [

	cards := (1 to: 4) collect: [ :each | self instantiate: FSCardPresenter ].
	emergencyFundGoal := (self instantiate: FSGoalPresenter)
		                     title: 'Emergency fund';
		                     yourself.
	apartmentGoal := (self instantiate: FSGoalPresenter)
		                 title: 'Apartment';
		                 yourself.
	projectionCards := #(  ).
	projectionsRow := SpBoxLayout newLeftToRight
		                  spacing: 12;
		                  yourself.
	projectionsNoteLabel := self detailLabel: ''.
	monthsTable := self newTable
		               addColumn: ((self column: 'Month' evaluated: [ :each | self monthNameOf: each key ]) width: 240);
		               addColumn: ((self column: 'Living expenses' evaluated: [ :each | each value wholeString ])
			                width: 140;
			                displayAlignment: [ :each | SpColumnAlignment right ];
			                yourself);
		               addColumn: (self column: '' evaluated: [ :each | '' ]);
		               yourself
]

{ #category : 'updating' }
FSSummaryPresenter >> newProjectionCard: aProjection [

	^ (self instantiate: FSCardPresenter)
		  caption: 'On ' , (self dayNameOf: aProjection date);
		  value: aProjection netWorth wholeString;
		  detail: '+' , aProjection income wholeAmountString , ' payments · -' , aProjection taxes wholeAmountString , ' taxes · -'
			  , aProjection expenses wholeAmountString , ' spending';
		  yourself
]

{ #category : 'accessing' }
FSSummaryPresenter >> projectionCaptions [

	^ projectionCards collect: [ :each | each captionText ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> projectionDetails [

	^ projectionCards collect: [ :each | each detailText ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> projectionValues [

	^ projectionCards collect: [ :each | each valueText ]
]

{ #category : 'accessing' }
FSSummaryPresenter >> projectionsNote [

	^ projectionsNoteLabel label
]

{ #category : 'updating' }
FSSummaryPresenter >> refresh [

	self refreshCards.
	self showGoal: emergencyFundGoal from: [ self showEmergencyFund ].
	self showGoal: apartmentGoal from: [ self showApartment ].
	self refreshProjections.
	monthsTable items: (finances monthsByLivingExpenses collect: [ :each | each -> (finances livingExpensesIn: each) ])
]

{ #category : 'updating' }
FSSummaryPresenter >> refreshCards [

	| month averaged |
	month := finances today month.
	averaged := finances averagedMonths.
	(cards at: 1)
		caption: 'Net worth';
		value: (self valueOf: [ (finances netWorthIn: FSCurrency bob) wholeString ]);
		detail: (self describe: [ '≈ ' , (finances netWorthIn: FSCurrency usd) wholeString ]).
	(cards at: 2)
		caption: 'Saved in ' , (self monthNameOf: month);
		value: (self valueOf: [ (finances savingsIn: month) wholeString ]);
		detail:
			(self describe: [ 'Income ' , (finances incomeIn: month) wholeString , ' · spent ' , (finances expensesIn: month) wholeString ]).
	(cards at: 3) caption: 'Average monthly spending'.
	averaged
		ifEmpty: [
			(cards at: 3)
				value: '—';
				detail: 'No complete month yet' ]
		ifNotEmpty: [
			(cards at: 3)
				value: (self valueOf: [ finances averageMonthlySpend wholeString ]);
				detail: (self monthNameOf: averaged first) , ' to ' , (self monthNameOf: averaged last) ].
	(cards at: 4)
		caption: 'The bank kept';
		value: finances totalBankCut wholeString;
		detail: (finances bankCutIn: month year) wholeString , ' in ' , month year printString
]

{ #category : 'updating' }
FSSummaryPresenter >> refreshProjections [
	"One card per projection date still to come, or a line saying why there is none"

	projectionsRow removeAll.
	projectionCards := #(  ).
	[
		projectionCards := (finances projections select: [ :each | each date > finances today ]) collect: [ :each |
			                   self newProjectionCard: each ].
		projectionsNoteLabel label:
			(projectionCards ifEmpty: [ 'No projection date still to come: add one in Plan' ] ifNotEmpty: [ '' ]) ]
		on: FSMissingRate
		do: [ :error | projectionsNoteLabel label: error messageText , ' yet: add it in Settings' ].
	projectionCards ifEmpty: [ ^ projectionsRow add: projectionsNoteLabel ].
	projectionCards do: [ :each | projectionsRow add: each ]
]

{ #category : 'descriptions' }
FSSummaryPresenter >> saved: saved of: target missing: missing done: isDone [
	"Like 10,624 of 80,000 USD · 69,376 USD to go"

	| text |
	text := saved wholeAmountString , ' of ' , target wholeString.
	isDone ifTrue: [ ^ text ].
	^ text , ' · ' , missing wholeString , ' to go'
]

{ #category : 'updating' }
FSSummaryPresenter >> showApartment [

	| goal |
	goal := finances apartmentGoal.
	apartmentGoal
		progress: goal progress;
		status: (self statusOf: goal progress done: 'reached');
		detail: (self
			 saved: goal saved
			 of: goal goal
			 missing: goal missing
			 done: goal isReached);
		forecast: (self forecastOf: goal)
]

{ #category : 'updating' }
FSSummaryPresenter >> showEmergencyFund [

	| fund |
	fund := finances emergencyFund.
	emergencyFundGoal
		progress: fund progress;
		status: (self statusOf: fund progress done: 'complete');
		detail: (self
			 saved: fund saved
			 of: fund target
			 missing: fund missing
			 done: fund isComplete);
		forecast: finances settings emergencyFundMonths printString , ' months of average spending'
]

{ #category : 'updating' }
FSSummaryPresenter >> showGoal: aGoal from: aBlock [
	"When an exchange rate is missing, the goal says which one and its bar stays empty"

	aBlock
		on: FSMissingRate
		do: [ :error |
			aGoal
				progress: 0;
				status: '—';
				detail: error messageText , ' yet: add it in Settings';
				forecast: '' ]
]

{ #category : 'descriptions' }
FSSummaryPresenter >> statusOf: aProgress done: aWord [
	"Like 13 % or 100 % · complete; a goal shows 100 % only once it is done"

	aProgress >= 1 ifTrue: [ ^ '100 % · ' , aWord ].
	^ (aProgress * 100) truncated printString , ' %'
]

{ #category : 'private' }
FSSummaryPresenter >> valueOf: aBlock [
	"A tile shows a dash when an exchange rate is missing; its detail says which one"

	^ aBlock
		  on: FSMissingRate
		  do: [ '—' ]
]
