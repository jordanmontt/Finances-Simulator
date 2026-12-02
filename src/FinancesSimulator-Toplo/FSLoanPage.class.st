"
I am the Loan page: how a home could be paid with a Bolivian home loan, social housing or commercial, for a term: each bank's rate (and, for a commercial loan, the path the TRE takes), its payments, the interest, the total to pay and its warnings, and where every number comes from.

The price and the down payment start from the plan (the apartment goal and what is saved for it); the income must be typed. The market is the one researched on 2 December 2026 (FSLoanMarket).
"
Class {
	#name : 'FSLoanPage',
	#superclass : 'FSPage',
	#instVars : [
		'market',
		'priceInput',
		'downPaymentInput',
		'incomeInput',
		'termSelect',
		'provenRentCheckbox',
		'simulateButton',
		'messageLabel',
		'cards',
		'offersTitle',
		'list',
		'rows',
		'sourcesButton',
		'sourcesBox'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'accessing' }
FSLoanPage class >> title [

	^ 'Loan'
]

{ #category : 'accessing' }
FSLoanPage >> cardCaptions [

	^ cards collect: [ :each | each captionText ]
]

{ #category : 'accessing' }
FSLoanPage >> cardDetails [

	^ cards collect: [ :each | each detailText ]
]

{ #category : 'accessing' }
FSLoanPage >> cardValues [

	^ cards collect: [ :each | each valueText ]
]

{ #category : 'rows' }
FSLoanPage >> cellsOf: aScenario [

	^ {
		  (aScenario bank , ' · ' , aScenario kindName).
		  aScenario loan firstPayment printString.
		  aScenario loan highestPayment printString.
		  aScenario loan totalInterest printString.
		  aScenario loan totalPaid printString }
]

{ #category : 'simulating' }
FSLoanPage >> checkProvenRent [

	provenRentCheckbox checked: true
]

{ #category : 'initialization' }
FSLoanPage >> fillInputs [
	"Start from the apartment goal and what is saved for it"

	priceInput text: (finances settings apartmentGoal amount printShowingDecimalPlaces: 2).
	downPaymentInput text: ([ finances apartmentGoal saved amount printShowingDecimalPlaces: 2 ]
		 on: FSMissingRate
		 do: [ '0' ])
]

{ #category : 'initialization' }
FSLoanPage >> initializeParts [

	market := FSLoanMarket december2026.
	rows := #(  ).
	priceInput := self newInputWithPlaceholder: '80.000'.
	downPaymentInput := self newInputWithPlaceholder: '20.000'.
	incomeInput := self newInputWithPlaceholder: 'After taxes, like 20.000'.
	provenRentCheckbox := ToCheckbox new
		                      label: (ToLabel text: 'A year of rent can be proven');
		                      yourself.
	simulateButton := ToButton new
		                  labelText: 'Simulate';
		                  clickAction: [ self simulate ];
		                  yourself.
	simulateButton addStamp: #primary.
	messageLabel := FSLabel detail: ''.
	cards := (1 to: 3) collect: [ :each | FSCardElement new ].
	offersTitle := FSLabel heading: ''.
	list := ToListElement new
		        useScrollbar: true;
		        nodeBuilder: [ :node :scenario :holder | node addChild: (self newRowOf: scenario) ];
		        yourself.
	termSelect := self newTermSelect.
	self fillInputs.
	self addChildren: {
		self newHomeCard.
		(self rowOf: cards).
		self newOffersCard.
		self newSourcesCard }
]

{ #category : 'accessing' }
FSLoanPage >> inputTexts [

	^ {
		  priceInput.
		  downPaymentInput.
		  incomeInput } collect: [ :each | each text asString ]
]

{ #category : 'accessing' }
FSLoanPage >> listedRowCount [

	^ list dataAccessor size
]

{ #category : 'accessing' }
FSLoanPage >> messageIsAnError [

	^ messageLabel colorToken = #'fs-color-loss'
]

{ #category : 'accessing' }
FSLoanPage >> messageText [

	^ messageLabel string
]

{ #category : 'initialization' }
FSLoanPage >> newHomeCard [

	^ self cardWith: {
		  (FSLabel heading: 'Your home').
		  (FSLabel detail: 'The price and the down payment start from your plan: the apartment goal and what is saved for it.').
		  (self formRowOf: {
			   (self field: 'Price, USD' with: priceInput).
			   (self field: 'Down payment, USD' with: downPaymentInput).
			   (self field: 'Monthly income, BOB' with: incomeInput).
			   (self field: 'Term' with: termSelect) }).
		  (ToElement new
			   layout: (BlLinearLayout horizontal interspace: 16) alignCenterLeft;
			   constraintsDo: [ :c |
				   c horizontal matchParent.
				   c vertical fitContent ];
			   addChildren: {
				   provenRentCheckbox.
				   ((FSLabel detail: self provenRentHint)
					    beWrapped;
					    yourself).
				   simulateButton };
			   yourself).
		  messageLabel }
]

{ #category : 'initialization' }
FSLoanPage >> newOffersCard [
	"The offers on a card that takes the height the page has left"

	^ (self cardWith: {
		   offersTitle.
		   ((FSLabel detail:
			     'Payments include the insurance. A commercial rate is the bank''s first rate for a year, then each year''s TRE plus the bank''s spread: each offer is shown for three paths of the TRE.')
			    beWrapped;
			    yourself).
		   (self
			    rowWith: (FSLabel caption: 'Bank and rate')
			    numbers:
			    (#( 'First payment' 'Highest payment' 'Total interest' 'Total to pay' ) collect: [ :each | FSLabel caption: each ])).
		   list })
		  constraintsDo: [ :c | c vertical matchParent ];
		  yourself
]

{ #category : 'rows' }
FSLoanPage >> newRowOf: aScenario [
	"The bank in bold, its rate below (and the path of the TRE in grey), then each warning in its own line"

	| lines rateLines |
	rateLines := self rateLinesOf: aScenario.
	lines := OrderedCollection new.
	lines add: ((FSLabel body: (self cellsOf: aScenario) first)
		 bold;
		 yourself).
	lines add: (FSLabel body: rateLines first).
	rateLines allButFirstDo: [ :each | lines add: (FSLabel detail: each) ].
	(self warningLinesOf: aScenario) do: [ :each |
		lines add: ((FSLabel text: '! ' , each size: 12 colorToken: #'fs-color-warning-text')
			 beWrapped;
			 yourself) ].
	^ self
		  rowWith: (ToElement new
			   layout: (BlLinearLayout vertical interspace: 2);
			   constraintsDo: [ :c | c vertical fitContent ];
			   addChildren: lines;
			   yourself)
		  numbers: ((self cellsOf: aScenario) allButFirst collect: [ :each | FSLabel body: each ])
]

{ #category : 'initialization' }
FSLoanPage >> newSourcesCard [
	"Folded: the offers need the room, and the sources are for checking, not for every visit"

	sourcesButton := ToButton new
		                 labelText: self showSourcesText;
		                 clickAction: [ self toggleSources ];
		                 yourself.
	sourcesBox := ToElement new
		              layout: (BlLinearLayout vertical interspace: 8);
		              constraintsDo: [ :c |
			              c horizontal matchParent.
			              c vertical fitContent ];
		              addChildren: (self sourceTexts collect: [ :each |
			               (FSLabel detail: each)
				               beWrapped;
				               yourself ]);
		              visibility: BlVisibility gone;
		              yourself.
	^ self cardWith: {
		  (ToElement new
			   layout: BlLinearLayout horizontal alignCenterLeft;
			   constraintsDo: [ :c |
				   c horizontal matchParent.
				   c vertical fitContent ];
			   addChildren: {
				   (ToElement new
					    layout: (BlLinearLayout vertical interspace: 2);
					    constraintsDo: [ :c |
						    c horizontal matchParent.
						    c vertical fitContent ];
					    addChildren: {
						    (FSLabel heading: 'Sources').
						    (FSLabel detail: 'Where every number comes from, with its date. Rates change: check them again before deciding.') };
					    yourself).
				   sourcesButton };
			   yourself).
		  sourcesBox }
]

{ #category : 'initialization' }
FSLoanPage >> newTermSelect [
	"Choosing another term simulates again"

	| select |
	select := ToSingleSelectElement new.
	select
		filtrable: false;
		dataViewBuilder: [ :view :years | view addChild: (ToLabel text: (self termNameOf: years)) ];
		constraintsDo: [ :c | c horizontal matchParent ].
	select popupListElement nodeBuilder: [ :node :years :holder | node addChild: (ToLabel text: (self termNameOf: years)) ].
	select popupListElement dataAccessor addAll: #( 5 10 15 20 ).
	select selecter selectIndex: 2.
	select addEventHandlerOn: ToSelectChangedEvent do: [ :event | self simulate ].
	^ select
]

{ #category : 'accessing' }
FSLoanPage >> offersTitleText [

	^ offersTitle string
]

{ #category : 'simulating' }
FSLoanPage >> pressSimulate [

	self press: simulateButton
]

{ #category : 'sources' }
FSLoanPage >> pressSources [

	self press: sourcesButton
]

{ #category : 'texts' }
FSLoanPage >> provenRentHint [

	^ 'For social housing, the bank asks for less income when you can show a year of rent paid: 2.50 times the payment instead of 2.85, for example.'
]

{ #category : 'rows' }
FSLoanPage >> rateLinesOf: aScenario [
	"The rate, and for a commercial loan the path of the TRE: the scenario's rate text joins them with a dot"

	^ (' · ' split: aScenario rateText) asArray
]

{ #category : 'updating' }
FSLoanPage >> refresh [

	cards with: #( 'You borrow' 'The home is worth' 'Social housing' ) do: [ :card :caption | card caption: caption ].
	self simulate
]

{ #category : 'rows' }
FSLoanPage >> rowWith: aBankElement numbers: someLabels [
	"The bank and its rate on the left, taking what the numbers leave; the numbers on the right of their columns"

	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 12) alignTopLeft;
		  padding: (BlInsets
			   top: 6
			   left: 0
			   bottom: 6
			   right: 16);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: { (aBankElement
			   constraintsDo: [ :c | c horizontal matchParent ];
			   yourself) } , (someLabels collect: [ :each | self cellOf: each width: 130 alignedRight: true ]);
		  yourself
]

{ #category : 'accessing' }
FSLoanPage >> rows [

	^ rows
]

{ #category : 'simulating' }
FSLoanPage >> selectTermNamed: aString [

	termSelect selecter selectIndex: (#( 5 10 15 20 ) findFirst: [ :years | (self termNameOf: years) = aString ])
]

{ #category : 'simulating' }
FSLoanPage >> showHomeOf: aSimulation [

	(cards at: 1)
		value: aSimulation principal printString;
		detail: 'The price less the down payment'.
	(cards at: 2)
		value: aSimulation priceInBolivianos printString;
		detail: aSimulation homeValueInUfv rounded asStringWithCommas , ' UFV'.
	aSimulation isSocialHousing ifFalse: [
		^ (cards at: 3)
			  value: 'No';
			  detail: 'Worth more than ' , market rules apartmentLimit asStringWithCommas , ' UFV' ].
	(cards at: 3)
		value: 'Yes, at ' , (aSimulation socialHousingRate * 100 printShowingDecimalPlaces: 2) , ' %';
		detail: 'Worth at most ' , market rules apartmentLimit asStringWithCommas , ' UFV: a fixed rate'
]

{ #category : 'simulating' }
FSLoanPage >> showNoOffersSaying: aString isError: aBoolean [

	self say: aString on: messageLabel isError: aBoolean.
	cards do: [ :each |
		each
			value: '—';
			detail: '' ].
	self showRows: #(  )
]

{ #category : 'simulating' }
FSLoanPage >> showRows: someScenarios [

	rows := someScenarios.
	list dataAccessor removeAll.
	list dataAccessor addAll: rows.
	offersTitle text: 'Offers over ' , (self termNameOf: self term)
]

{ #category : 'sources' }
FSLoanPage >> showSourcesText [

	^ 'Show the sources'
]

{ #category : 'simulating' }
FSLoanPage >> simulate [
	"Show the offers for the typed home and income, or say what is missing or cannot be read"

	| parser simulation |
	parser := FSInputParser new.
	simulation := [
		              incomeInput text asString trimBoth ifEmpty: [
			              ^ self showNoOffersSaying: 'Type your monthly income, in bolivianos, to see the offers.' isError: false ].
		              FSLoanSimulation
			              market: market
			              price: (FSMoney usd: (parser decimalFrom: priceInput text asString))
			              downPayment: (FSMoney usd: (parser decimalFrom: downPaymentInput text asString))
			              monthlyIncome: (FSMoney bob: (parser decimalFrom: incomeInput text asString))
			              provenRent: provenRentCheckbox isChecked ]
		              on: FSInvalidInput
		              do: [ :error | ^ self showNoOffersSaying: error messageText isError: true ].
	self say: '' on: messageLabel isError: false.
	self showHomeOf: simulation.
	self showRows: (simulation scenariosFor: self term)
]

{ #category : 'texts' }
FSLoanPage >> sourceTexts [
	"Where every number comes from, one line each"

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
	^ lines asArray
]

{ #category : 'sources' }
FSLoanPage >> sourcesAreShown [

	^ sourcesBox visibility isVisible
]

{ #category : 'sources' }
FSLoanPage >> sourcesButtonText [

	^ sourcesButton labelText asString
]

{ #category : 'updating' }
FSLoanPage >> stopListening [

	super stopListening.
	self stopFilterOf: termSelect
]

{ #category : 'simulating' }
FSLoanPage >> term [

	^ termSelect popupListElement dataAccessor at: termSelect selectionModel selectedIndexes first
]

{ #category : 'texts' }
FSLoanPage >> termNameOf: years [

	^ years printString , ' years'
]

{ #category : 'sources' }
FSLoanPage >> toggleSources [

	sourcesBox visibility: (self sourcesAreShown
		 ifTrue: [ BlVisibility gone ]
		 ifFalse: [ BlVisibility visible ]).
	sourcesButton labelText: (self sourcesAreShown
		 ifTrue: [ 'Hide the sources' ]
		 ifFalse: [ self showSourcesText ])
]

{ #category : 'simulating' }
FSLoanPage >> typePrice: aPrice downPayment: aDownPayment income: anIncome [

	priceInput text: aPrice.
	downPaymentInput text: aDownPayment.
	incomeInput text: anIncome
]

{ #category : 'rows' }
FSLoanPage >> warningLinesOf: aScenario [

	^ aScenario warnings asArray
]
