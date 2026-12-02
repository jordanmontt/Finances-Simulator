"
I am the main window of FinancesSimulator: one tab per page (Summary, Movements, Exchange, Plan, Settings). Every page is built when I open, and every page stops listening to the finances when my window closes.
"
Class {
	#name : 'FSMainPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'finances',
		'pages',
		'notebook'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'layout' }
FSMainPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: notebook;
		  yourself
]

{ #category : 'initialization' }
FSMainPresenter >> initializePresenters [

	pages := {
		         ('Summary' -> FSSummaryPresenter).
		         ('Charts' -> FSChartsPresenter).
		         ('Movements' -> FSMovementsPresenter).
		         ('Exchange' -> FSExchangePresenter).
		         ('Plan' -> FSPlanPresenter).
		         ('Loan' -> FSLoanPresenter).
		         ('Settings' -> FSSettingsPresenter) } collect: [ :each | each key -> (self instantiate: each value on: finances) ].
	notebook := self newNotebook.
	pages do: [ :each | notebook addPageTitle: each key provider: [ each value ] ]
]

{ #category : 'initialization' }
FSMainPresenter >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: self application windowTitle;
		initialExtent: 1250 @ 760;
		whenClosedDo: [ self stopListening ]
]

{ #category : 'accessing' }
FSMainPresenter >> pageTitles [

	^ pages collect: [ :each | each key ]
]

{ #category : 'initialization' }
FSMainPresenter >> setModelBeforeInitialization: aFinances [

	finances := aFinances
]

{ #category : 'updating' }
FSMainPresenter >> stopListening [

	pages do: [ :each | each value stopListening ]
]
