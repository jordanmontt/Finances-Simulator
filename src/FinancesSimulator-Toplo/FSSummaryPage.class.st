"
I am the Summary page: four cards with the key numbers, the two savings goals, the net worth month by month and then projected, and the months that cost the most, as a table beside their bars.
"
Class {
	#name : 'FSSummaryPage',
	#superclass : 'FSPage',
	#instVars : [
		'cards',
		'emergencyFundGoal',
		'apartmentGoal',
		'netWorthChart',
		'monthsTable',
		'monthsChart',
		'chartData',
		'netWorthExplanationLabel',
		'monthsTableRows',
		'expensiveMonthsExplanationLabel'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'accessing' }
FSSummaryPage class >> title [

	^ 'Summary'
]

{ #category : 'accessing' }
FSSummaryPage >> apartmentDetail [

	^ apartmentGoal detailText
]

{ #category : 'accessing' }
FSSummaryPage >> apartmentForecast [

	^ apartmentGoal forecastText
]

{ #category : 'accessing' }
FSSummaryPage >> apartmentProgress [

	^ apartmentGoal progress
]

{ #category : 'accessing' }
FSSummaryPage >> apartmentStatus [

	^ apartmentGoal statusText
]

{ #category : 'updating' }
FSSummaryPage >> bankCutDetail [

	finances conversions ifEmpty: [ ^ 'No bank invoice yet' ].
	^ (finances totalBankCutRatio * 100 printShowingDecimalPlaces: 1) , ' % of what the euros were worth'
]

{ #category : 'accessing' }
FSSummaryPage >> cardCaptions [

	^ cards collect: [ :each | each captionText ]
]

{ #category : 'accessing' }
FSSummaryPage >> cardDetails [

	^ cards collect: [ :each | each detailText ]
]

{ #category : 'accessing' }
FSSummaryPage >> cardValues [

	^ cards collect: [ :each | each valueText ]
]

{ #category : 'accessing' }
FSSummaryPage >> emergencyFundDetail [

	^ emergencyFundGoal detailText
]

{ #category : 'accessing' }
FSSummaryPage >> emergencyFundForecast [

	^ emergencyFundGoal forecastText
]

{ #category : 'accessing' }
FSSummaryPage >> emergencyFundProgress [

	^ emergencyFundGoal progress
]

{ #category : 'accessing' }
FSSummaryPage >> emergencyFundStatus [

	^ emergencyFundGoal statusText
]

{ #category : 'accessing' }
FSSummaryPage >> expensiveMonthRows [
	"Month name and what it cost, one per line of the table"

	^ self expensiveMonths collect: [ :each |
		  {
			  (self monthNameOf: each).
			  (finances livingExpensesIn: each) wholeAmountString } ]
]

{ #category : 'accessing' }
FSSummaryPage >> expensiveMonths [
	"The six months that cost the most, the most expensive first; none while a rate they need is missing"

	| months |
	months := [ finances monthsByLivingExpenses ]
		          on: FSMissingRate
		          do: [ ^ #(  ) ].
	^ months first: (months size min: 6)
]

{ #category : 'accessing' }
FSSummaryPage >> expensiveMonthsChart [

	^ monthsChart
]

{ #category : 'accessing' }
FSSummaryPage >> expensiveMonthsExplanation [

	^ expensiveMonthsExplanationLabel string
]

{ #category : 'goals' }
FSSummaryPage >> forecastOf: aGoalProgress [

	aGoalProgress isReached ifTrue: [ ^ '' ].
	aGoalProgress isReachable ifFalse: [ ^ 'Not reachable at the current pace' ].
	^ 'About ' , aGoalProgress monthsToReach printString , ' months (' , (aGoalProgress yearsToReach printShowingDecimalPlaces: 1)
	  , ' years) at ' , aGoalProgress monthlyPace wholeString , ' a month'
]

{ #category : 'initialization' }
FSSummaryPage >> initializeParts [

	chartData := FSChartData on: finances.
	cards := (1 to: 4) collect: [ :each | FSCardElement new ].
	emergencyFundGoal := FSGoalElement new
		                     title: 'Emergency fund';
		                     yourself.
	apartmentGoal := FSGoalElement new
		                 title: 'Apartment';
		                 yourself.
	netWorthExplanationLabel := FSLabel detail: ''.
	netWorthChart := FSBarChartElement new.
	expensiveMonthsExplanationLabel := FSLabel detail: ''.
	monthsChart := FSBarChartElement new
		               beHorizontal;
		               colors: [ :bar | self expenseColor ];
		               yourself.
	self addChildren: {
		(self rowOf: cards).
		(self rowOf: {
			 emergencyFundGoal.
			 apartmentGoal }).
		(self
			 section: 'Your net worth, past and projected'
			 explained: netWorthExplanationLabel
			 with: (self chartCardOf: netWorthChart height: 240)).
		(self section: 'Most expensive months' explained: expensiveMonthsExplanationLabel with: (self rowOf: {
			  self newMonthsTable.
			  (self chartCardOf: monthsChart height: 200) })) }
]

{ #category : 'accessing' }
FSSummaryPage >> netWorthChart [

	^ netWorthChart
]

{ #category : 'accessing' }
FSSummaryPage >> netWorthExplanation [

	^ netWorthExplanationLabel string
]

{ #category : 'initialization' }
FSSummaryPage >> newMonthsTable [
	"A card with a line per month: its name, and what it cost on the right"

	monthsTableRows := ToElement new
		                   layout: (BlLinearLayout vertical interspace: 6);
		                   constraintsDo: [ :c |
			                   c horizontal matchParent.
			                   c vertical fitContent ];
		                   yourself.
	^ ToElement new
		  layout: (BlLinearLayout vertical interspace: 8);
		  padding: (BlInsets
			   top: 12
			   left: 14
			   bottom: 12
			   right: 14);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical exact: 200 ];
		  addChildren: {
			  (self tableRowOf: (FSLabel caption: 'Month') and: (FSLabel caption: 'Spent, BOB')).
			  monthsTableRows };
		  defaultSkin: FSCardSkin new;
		  yourself
]

{ #category : 'updating' }
FSSummaryPage >> refresh [

	self refreshCards.
	self showGoal: emergencyFundGoal from: [ self showEmergencyFund ].
	self showGoal: apartmentGoal from: [ self showApartment ].
	self refreshNetWorth.
	self refreshExpensiveMonths
]

{ #category : 'updating' }
FSSummaryPage >> refreshCards [

	| month averaged |
	month := finances today month.
	averaged := finances averagedMonths.
	self showNetWorth.
	(cards at: 2) caption: 'Saved in ' , (self monthNameOf: month).
	self showSavingsIn: month.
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
		detail: self bankCutDetail
]

{ #category : 'updating' }
FSSummaryPage >> refreshExpensiveMonths [

	| months |
	months := self expensiveMonths.
	expensiveMonthsExplanationLabel text: ([
		 finances monthsByLivingExpenses.
		 'Living expenses, taxes left out' ]
			 on: FSMissingRate
			 do: [ :error | error messageText , ' yet: add it in Settings' ]).
	monthsTableRows
		removeChildren;
		addChildren:
			(self expensiveMonthRows collect: [ :each | self tableRowOf: (FSLabel body: each first) and: (FSLabel body: each second) ]).
	monthsChart bars: (months collect: [ :each | (self shortNameOf: each) -> (finances livingExpensesIn: each) amount ])
]

{ #category : 'updating' }
FSSummaryPage >> refreshNetWorth [
	"The months, then the projections still to come in a lighter colour; hovering a projection tells its parts"

	| projectionsByLabel projectedBars |
	projectionsByLabel := Dictionary new.
	chartData projectionsToCome do: [ :each | projectionsByLabel at: (self dayNameOf: each date) put: each ].
	projectedBars := chartData projectionsToCome collect: [ :each | (self dayNameOf: each date) -> each netWorth amount ].
	netWorthExplanationLabel text: (chartData missingRateText ifEmpty: [
		 'At the end of each month; the lighter bars are what the plan projects. Hover a bar for its parts.' ]).
	netWorthChart
		colors: [ :bar |
			(projectionsByLabel includesKey: bar key)
				ifTrue: [ self projectionColor ]
				ifFalse: [ self savingColor ] ];
		tips: [ :bar |
			projectionsByLabel
				at: bar key
				ifPresent: [ :projection | self tipOfProjection: projection ]
				ifAbsent: [ bar key , ' · ' , (FSMoney bob: bar value) wholeString ] ];
		bars: chartData netWorthBars , projectedBars
]

{ #category : 'goals' }
FSSummaryPage >> saved: saved of: target missing: missing done: isDone [
	"Like 10,624 of 80,000 USD · 69,376 USD to go"

	| text |
	text := saved wholeAmountString , ' of ' , target wholeString.
	isDone ifTrue: [ ^ text ].
	^ text , ' · ' , missing wholeString , ' to go'
]

{ #category : 'goals' }
FSSummaryPage >> showApartment [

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

{ #category : 'goals' }
FSSummaryPage >> showEmergencyFund [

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

{ #category : 'goals' }
FSSummaryPage >> showGoal: aGoal from: aBlock [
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

{ #category : 'updating' }
FSSummaryPage >> showNetWorth [
	"In bolivianos, and about how much in dollars; a missing rate is named instead"

	| card |
	card := cards at: 1.
	card caption: 'Net worth'.
	[
		card
			value: (finances netWorthIn: FSCurrency bob) wholeString;
			detail: '≈ ' , (finances netWorthIn: FSCurrency usd) wholeString ]
		on: FSMissingRate
		do: [ :error |
			card
				value: '—';
				detail: error messageText , ' yet: add it in Settings' ]
]

{ #category : 'updating' }
FSSummaryPage >> showSavingsIn: aMonth [
	"Money saved is green with a plus, money lost red"

	| card |
	card := cards at: 2.
	[
		| savings |
		savings := finances savingsIn: aMonth.
		card
			value: (savings amount > 0
				 ifTrue: [ '+' , savings wholeString ]
				 ifFalse: [ savings wholeString ]);
			valueColorToken: (savings amount >= 0
				 ifTrue: [ #'fs-color-gain' ]
				 ifFalse: [ #'fs-color-loss' ]);
			detail: 'Income ' , (finances incomeIn: aMonth) wholeString , ' · spent ' , (finances expensesIn: aMonth) wholeString ]
		on: FSMissingRate
		do: [ :error |
			card
				value: '—';
				valueColorToken: #'color-text';
				detail: error messageText , ' yet: add it in Settings' ]
]

{ #category : 'goals' }
FSSummaryPage >> statusOf: aProgress done: aWord [
	"Like 13 % or 100 % · complete; a goal shows 100 % only once it is done"

	aProgress >= 1 ifTrue: [ ^ '100 % · ' , aWord ].
	^ (aProgress * 100) truncated printString , ' %'
]

{ #category : 'initialization' }
FSSummaryPage >> tableRowOf: aLabel and: anAmountLabel [
	"The amount is right-aligned, so the amounts line up"

	^ ToElement new
		  layout: BlLinearLayout horizontal;
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  aLabel.
			  (ToElement new constraintsDo: [ :c |
				   c horizontal matchParent.
				   c vertical exact: 1 ]).
			  anAmountLabel };
		  yourself
]

{ #category : 'updating' }
FSSummaryPage >> tipOfProjection: aProjection [
	"Like 31 Oct 2027, projected · 312,400 BOB · +280,000 payments · -70,000 taxes · -45,000 spending"

	^ (self dayNameOf: aProjection date) , ', projected · ' , aProjection netWorth wholeString , ' · +'
	  , aProjection income wholeAmountString , ' payments · -' , aProjection taxes wholeAmountString , ' taxes · -'
	  , aProjection expenses wholeAmountString , ' spending'
]
