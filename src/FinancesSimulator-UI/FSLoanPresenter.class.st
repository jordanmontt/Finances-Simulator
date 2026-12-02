"
I am the Loan page: how a home could be paid with a Bolivian home loan, social housing or commercial, for a term, with each bank's rate, payments, interest and warnings, and where every number comes from.

The price and the down payment start from the plan (the apartment goal and what is saved for it); the income must be typed. The market is the one researched on 2 December 2026 (FSLoanMarket).
"
Class {
	#name : 'FSLoanPresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'market',
		'priceInput',
		'downPaymentInput',
		'incomeInput',
		'provenRentCheckBox',
		'termList',
		'simulateButton',
		'homeLabel',
		'table',
		'messageLabel',
		'sourcesArea'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'accessing' }
FSLoanPresenter >> cellsOf: aScenario [

	^ {
		  aScenario bank.
		  aScenario kindName.
		  aScenario rateText.
		  aScenario loan firstPayment printString.
		  aScenario loan highestPayment printString.
		  aScenario loan totalInterest printString.
		  (' · ' join: aScenario warnings) }
]

{ #category : 'initialization' }
FSLoanPresenter >> connectPresenters [

	termList whenSelectedItemChangedDo: [ self simulate ].
	super connectPresenters
]

{ #category : 'layout' }
FSLoanPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 16;
		  spacing: 8;
		  add: (self headingLabel: 'Your home') expand: false;
		  add: (self row: 'Price, USD' with: priceInput) expand: false;
		  add: (self row: 'Down payment, USD' with: downPaymentInput) expand: false;
		  add: (self row: 'Monthly income, BOB' with: incomeInput) expand: false;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 8;
			   vAlignCenter;
			   add: termList width: 110;
			   add: provenRentCheckBox expand: false;
			   add: simulateButton expand: false;
			   yourself)
		  expand: false;
		  add: homeLabel expand: false;
		  add: messageLabel expand: false;
		  add: (self
			   section: 'Offers'
			   explained: 'Payments include the insurance; a commercial rate follows the TRE after its first year'
			   with: table);
		  add: (self headingLabel: 'Sources') expand: false;
		  add: (self detailLabel: 'Rates change: check them again before deciding') expand: false;
		  add: sourcesArea height: 110;
		  yourself
]

{ #category : 'initialization' }
FSLoanPresenter >> fillInputs [
	"Start from the apartment goal and what is saved for it"

	priceInput text: (finances settings apartmentGoal amount printShowingDecimalPlaces: 2).
	downPaymentInput text: ([ finances apartmentGoal saved amount printShowingDecimalPlaces: 2 ]
		 on: FSMissingRate
		 do: [ '0' ])
]

{ #category : 'descriptions' }
FSLoanPresenter >> homeDescriptionOf: aSimulation [

	^ String streamContents: [ :stream |
		  stream << 'You borrow ' << aSimulation principal printString << ' · the home is worth '
		  << aSimulation priceInBolivianos printString << ', ' << aSimulation homeValueInUfv rounded asStringWithCommas << ' UFV: '.
		  aSimulation isSocialHousing
			  ifTrue: [ stream << 'social housing at ' << (aSimulation socialHousingRate * 100 printShowingDecimalPlaces: 2) << ' %' ]
			  ifFalse: [
			  stream << 'too expensive for social housing (at most ' << market rules apartmentLimit asStringWithCommas << ' UFV)' ] ]
]

{ #category : 'accessing' }
FSLoanPresenter >> homeText [

	^ homeLabel label
]

{ #category : 'initialization' }
FSLoanPresenter >> initializePresenters [

	market := FSLoanMarket december2026.
	priceInput := self newTextInput.
	downPaymentInput := self newTextInput.
	incomeInput := self newTextInput
		               placeholder: 'What you earn a month, after taxes';
		               yourself.
	provenRentCheckBox := self newCheckBox
		                      label: 'A year of rent can be proven';
		                      yourself.
	termList := self newDropList
		            display: [ :years | years printString , ' years' ];
		            items: #( 5 10 15 20 );
		            selectItem: 10;
		            yourself.
	simulateButton := self newButton
		                  label: 'Simulate';
		                  action: [ self simulate ];
		                  yourself.
	homeLabel := self newValueLabel.
	table := self newTable.
	table
		addColumn: (self column: 'Bank' width: 110 evaluated: [ :each | (self cellsOf: each) at: 1 ]);
		addColumn: (self column: 'Loan' width: 100 evaluated: [ :each | (self cellsOf: each) at: 2 ]);
		addColumn: (self column: 'Rate' width: 480 evaluated: [ :each | (self cellsOf: each) at: 3 ]);
		addColumn: (self numberColumn: 'First payment' width: 110 evaluated: [ :each | (self cellsOf: each) at: 4 ]);
		addColumn: (self numberColumn: 'Highest payment' width: 120 evaluated: [ :each | (self cellsOf: each) at: 5 ]);
		addColumn: (self numberColumn: 'Total interest' width: 120 evaluated: [ :each | (self cellsOf: each) at: 6 ]);
		addColumn: (self column: 'Warnings' evaluated: [ :each | (self cellsOf: each) at: 7 ]).
	messageLabel := self newLabel
		                addStyle: 'fsError';
		                yourself.
	sourcesArea := self newText
		               beNotEditable;
		               text: self sourcesDescription;
		               yourself.
	self fillInputs
]

{ #category : 'accessing' }
FSLoanPresenter >> inputTexts [

	^ {
		  priceInput.
		  downPaymentInput.
		  incomeInput } collect: [ :each | each text asString ]
]

{ #category : 'accessing' }
FSLoanPresenter >> messageText [

	^ messageLabel label
]

{ #category : 'simulating' }
FSLoanPresenter >> pressSimulate [

	simulateButton click
]

{ #category : 'updating' }
FSLoanPresenter >> refresh [

	self simulate
]

{ #category : 'accessing' }
FSLoanPresenter >> rows [

	^ table items
]

{ #category : 'simulating' }
FSLoanPresenter >> selectTermNamed: aString [

	termList selectItem: (termList items detect: [ :years | years printString , ' years' = aString ])
]

{ #category : 'actions' }
FSLoanPresenter >> simulate [
	"Show the scenarios of the typed home and income, or say which value cannot be read"

	| parser simulation |
	parser := FSInputParser new.
	simulation := [
		              incomeInput text asString trimBoth ifEmpty: [ FSInvalidInput signal: 'Type the monthly income, in bolivianos' ].
		              FSLoanSimulation
			              market: market
			              price: (FSMoney usd: (parser decimalFrom: priceInput text))
			              downPayment: (FSMoney usd: (parser decimalFrom: downPaymentInput text))
			              monthlyIncome: (FSMoney bob: (parser decimalFrom: incomeInput text))
			              provenRent: provenRentCheckBox state ]
		              on: FSInvalidInput
		              do: [ :error |
			              table items: #(  ).
			              homeLabel label: ''.
			              ^ messageLabel label: error messageText ].
	messageLabel label: ''.
	homeLabel label: (self homeDescriptionOf: simulation).
	table items: (simulation scenariosFor: termList selectedItem)
]

{ #category : 'descriptions' }
FSLoanPresenter >> sourcesDescription [

	| lines |
	lines := OrderedCollection new.
	lines
		add: (String streamContents: [ :stream |
			 stream << 'Dollar rate (' << (FSRate stringOf: market exchangeRate) << ' BOB) and UFV (' << (FSRate stringOf: market ufv)
			 << ' BOB): ' << market referenceSource printString ]);
		add: 'TRE: ' , market treSource printString;
		add: (String streamContents: [ :stream |
			 stream << 'TRE ceiling (' << (FSRate percentStringOf: market treCeiling) << ', the low end of what new term deposits pay): '
			 << market treCeilingSource printString ]);
		add: 'Social housing rules: ' , market rules source printString;
		add: 'Property insurance: ' , market propertyInsuranceSource printString.
	(market offers collect: [ :each | each bank , ': ' , each source printString ]) do: [ :each |
		(lines includes: each) ifFalse: [ lines add: each ] ].
	^ String cr join: lines
]

{ #category : 'accessing' }
FSLoanPresenter >> sourcesText [

	^ sourcesArea text asString
]

{ #category : 'simulating' }
FSLoanPresenter >> typePrice: aPrice downPayment: aDownPayment income: anIncome [

	priceInput text: aPrice.
	downPaymentInput text: aDownPayment.
	incomeInput text: anIncome
]
