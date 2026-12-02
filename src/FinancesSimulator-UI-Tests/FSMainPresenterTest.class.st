"
I test the main window's presenter, without opening it.
"
Class {
	#name : 'FSMainPresenterTest',
	#superclass : 'FSPresenterTest',
	#instVars : [
		'main'
	],
	#category : 'FinancesSimulator-UI-Tests-Presenters',
	#package : 'FinancesSimulator-UI-Tests',
	#tag : 'Presenters'
}

{ #category : 'running' }
FSMainPresenterTest >> setUp [

	super setUp.
	main := self presenterOn: FSMainPresenter
]

{ #category : 'tests' }
FSMainPresenterTest >> testOnePagePerTopic [

	self assert: main pageTitles equals: #( 'Summary' 'Charts' 'Movements' 'Exchange' 'Plan' 'Loan' 'Settings' )
]

{ #category : 'tests' }
FSMainPresenterTest >> testStopListeningReleasesEveryPage [

	self assert: finances hasListeners.
	main stopListening.
	self deny: finances hasListeners
]
