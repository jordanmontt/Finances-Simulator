"
I test the window's navigation between pages.
"
Class {
	#name : 'FSMainElementTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'main'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'tests' }
FSMainElementTest >> setUp [

	super setUp.
	main := FSMainElement on: finances in: (FSToploApplication onFolder: FileSystem memory root / 'data')
]

{ #category : 'tests' }
FSMainElementTest >> testClickingANavigationButtonGoesToItsPage [

	self showInWindow: main.
	[
		self inWindow: [ (main navigationButtonTitled: 'Charts') dispatchEvent: BlMouseUpEvent primary asClickEvent ].
		self assert: main currentPageTitle equals: 'Charts'.
		self assert: (main navigationButtonTitled: 'Charts') isChecked.
		self deny: (main navigationButtonTitled: 'Summary') isChecked ] ensure: [ self closeWindowOf: main ]
]

{ #category : 'tests' }
FSMainElementTest >> testEveryPageShowsFinancesThatMissARate [
	"After a first import, money in euros and no rate yet: no page may fail to draw, they say which rate to add"

	| pages |
	pages := FSMainElement on: self spendingInEurosOnly in: (FSToploApplication onFolder: FileSystem memory root / 'data').
	pages stopListening.
	self assert: pages pageTitles size equals: FSMainElement pageClasses size
]

{ #category : 'tests' }
FSMainElementTest >> testEveryPageShowsInAWindow [
	"Laying out and drawing a page runs code the page tests never reach. The pages change in the window's own process, as a click would change them"

	self showInWindow: main.
	[
		main pageTitles do: [ :each |
			self inWindow: [ main showPageTitled: each ].
			self assert: main currentPageTitle equals: each.
			self assert: main shownPage width > 0 ] ] ensure: [ self closeWindowOf: main ]
]

{ #category : 'tests' }
FSMainElementTest >> testGoesToAPage [

	main showPageTitled: 'Charts'.
	self assert: main currentPageTitle equals: 'Charts'.
	self assert: main shownPage class equals: FSChartsPage.
	main showPageTitled: 'Summary'.
	self assert: main shownPage class equals: FSSummaryPage
]

{ #category : 'tests' }
FSMainElementTest >> testShowsTheSummaryFirst [

	self assert: main pageTitles equals: #( 'Summary' 'Charts' 'Movements' 'Exchange' 'Plan' 'Loan' 'Settings' ).
	self assert: main currentPageTitle equals: 'Summary'.
	self assert: main shownPage class equals: FSSummaryPage
]

{ #category : 'tests' }
FSMainElementTest >> testStopListeningStopsEveryPage [

	main stopListening.
	self deny: finances hasListeners
]
