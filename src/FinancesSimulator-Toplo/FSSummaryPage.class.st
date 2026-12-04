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
		'monthsTable',
		'monthsChart',
		'chartData',
		'netWorthExplanationLabel',
		'monthsTableRows',
		'expensiveMonthsExplanationLabel',
		'netWorthCharts',
		'netWorthStack'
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
			  ((finances livingExpensesIn: each) at: FSCurrency bob) wholeAmountString } ]
]

{ #category : 'accessing' }
FSSummaryPage >> expensiveMonths [
	"The six months that cost the most in bolivianos, where the living costs are, the most expensive first"

	| months |
	months := (finances monthsByLivingExpensesIn: FSCurrency bob) reject: [ :each |
		          ((finances livingExpensesIn: each) at: FSCurrency bob) isZero ].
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
	netWorthCharts := Dictionary new.
	netWorthStack := ToElement new
		                 layout: (BlLinearLayout horizontal interspace: 12);
		                 constraintsDo: [ :c |
			                 c horizontal matchParent.
			                 c vertical matchParent ];
		                 yourself.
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
			 with: (self chartCardOf: netWorthStack height: 240)).
		(self section: 'Most expensive months' explained: expensiveMonthsExplanationLabel with: (self rowOf: {
			  self newMonthsTable.
			  (self chartCardOf: monthsChart height: 200) })) }
]

{ #category : 'accessing' }
FSSummaryPage >> netWorthChartIn: aCurrency [

	^ netWorthCharts at: aCurrency
]

{ #category : 'accessing' }
FSSummaryPage >> netWorthChartTitles [

	^ netWorthStack children collect: [ :each | each title ] as: Array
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
FSSummaryPage >> newNetWorthChartIn: aCurrency projections: projectionsByLabel [

	| projected |
	projected := chartData projectionsToCome collect: [ :each | (self dayNameOf: each date) -> (each netWorth at: aCurrency) amount ].
	^ FSBarChartElement new
		  title: aCurrency code;
		  constraintsDo: [ :c | c horizontal matchParent ];
		  colors: [ :bar |
			  (projectionsByLabel includesKey: bar key)
				  ifTrue: [ self projectionColor ]
				  ifFalse: [ self savingColor ] ];
		  tips: [ :bar |
			  projectionsByLabel
				  at: bar key
				  ifPresent: [ :projection | self tipOfProjection: projection in: aCurrency ]
				  ifAbsent: [ bar key , ' · ' , (FSMoney amount: bar value currency: aCurrency) wholeString ] ];
		  bars: (chartData netWorthBarsIn: aCurrency) , projected;
		  yourself
]

{ #category : 'goals' }
FSSummaryPage >> noteOf: anEstimate [
	"Like · other currencies ≈ at the rates of 30 Nov 2026, or nothing when nothing was converted"

	anEstimate isConverted ifFalse: [ ^ '' ].
	^ ' · other currencies ≈ at the rates of ' , (self dayNameOf: anEstimate date)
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
				value: (self wholeStringOf: finances averageMonthlySpend);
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
	expensiveMonthsExplanationLabel text: 'Living expenses in bolivianos, taxes left out'.
	monthsTableRows
		removeChildren;
		addChildren:
			(self expensiveMonthRows collect: [ :each | self tableRowOf: (FSLabel body: each first) and: (FSLabel body: each second) ]).
	monthsChart bars:
		(months collect: [ :each | (self shortNameOf: each) -> ((finances livingExpensesIn: each) at: FSCurrency bob) amount ])
]

{ #category : 'updating' }
FSSummaryPage >> refreshNetWorth [
	"One chart per currency: the months, then the projections still to come in a lighter colour; hovering a projection tells its parts"

	| projectionsByLabel |
	projectionsByLabel := Dictionary new.
	chartData projectionsToCome do: [ :each | projectionsByLabel at: (self dayNameOf: each date) put: each ].
	netWorthExplanationLabel text: (chartData missingProjectionText ifEmpty: [
		 'At the end of each month; the lighter bars are what the plan projects. Hover a bar for its parts.' ]).
	netWorthCharts := Dictionary new.
	chartData currencies do: [ :each | netWorthCharts at: each put: (self newNetWorthChartIn: each projections: projectionsByLabel) ].
	netWorthStack
		removeChildren;
		addChildren: (chartData currencies collect: [ :each | netWorthCharts at: each ])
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
		forecast: (self forecastOf: goal) , (self noteOf: goal estimate)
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
		forecast:
			finances settings emergencyFundMonths printString , ' months of average spending in BOB' , (self noteOf: fund estimate)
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
	"Each currency apart, and about how much in all in bolivianos, at the rates of a date; a missing rate is named instead"

	| card |
	card := cards at: 1.
	card
		caption: 'Net worth';
		value: (self wholeStringOf: finances netWorth).
	[
		| estimate |
		estimate := finances netWorthEstimateIn: FSCurrency bob.
		card detail: (estimate isConverted
			 ifTrue: [ '≈ ' , estimate money wholeString , ' at the rates of ' , (self dayNameOf: estimate date) ]
			 ifFalse: [ 'Only in bolivianos' ]) ]
		on: FSMissingRate
		do: [ :error | card detail: error messageText , ' yet: add it in Settings' ]
]

{ #category : 'updating' }
FSSummaryPage >> showSavingsIn: aMonth [
	"Each currency with its sign: money saved is green with a plus, money lost red, both at once in neither colour"

	| savings moneys |
	savings := finances savingsIn: aMonth.
	moneys := savings moneys.
	(cards at: 2)
		value: (savings isZero
			 ifTrue: [ '0' ]
			 ifFalse: [
				 ' · ' join: (moneys collect: [ :each |
					  (each isPositive
						   ifTrue: [ '+' ]
						   ifFalse: [ '' ]) , each wholeString ]) ]);
		valueColorToken: ((moneys allSatisfy: [ :each | each isNegative ])
			 ifTrue: [ #'fs-color-loss' ]
			 ifFalse: [
				 (moneys allSatisfy: [ :each | each isNegative not ])
					 ifTrue: [ #'fs-color-gain' ]
					 ifFalse: [ #'color-text' ] ]);
		detail:
			'Income ' , (self wholeStringOf: (finances incomeIn: aMonth)) , ' · spent '
			, (self wholeStringOf: (finances expensesIn: aMonth))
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
FSSummaryPage >> tipOfProjection: aProjection in: aCurrency [
	"Like 31 Oct 2027, projected · 312,400 BOB · +280,000 payments · -70,000 taxes · -45,000 spending"

	^ (self dayNameOf: aProjection date) , ', projected · ' , (aProjection netWorth at: aCurrency) wholeString , ' · +'
	  , (aProjection income at: aCurrency) wholeAmountString , ' payments · -' , (aProjection taxes at: aCurrency) wholeAmountString
	  , ' taxes · -' , (aProjection expenses at: aCurrency) wholeAmountString , ' spending'
]
