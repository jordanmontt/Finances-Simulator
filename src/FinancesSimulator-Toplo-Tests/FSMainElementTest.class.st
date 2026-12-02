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
	main := FSMainElement on: finances
]

{ #category : 'tests' }
FSMainElementTest >> testClickingANavigationButtonGoesToItsPage [

	| space |
	space := BlSpace new
		         host: BlHeadlessHost default;
		         toTheme: FSTheme new;
		         yourself.
	[
		space root addChild: main.
		space
			show;
			settle.
		(main navigationButtonTitled: 'Charts') eventSimulator click.
		self assert: main currentPageTitle equals: 'Charts'.
		self assert: (main navigationButtonTitled: 'Charts') isChecked.
		self deny: (main navigationButtonTitled: 'Summary') isChecked ] ensure: [ space close ]
]

{ #category : 'tests' }
FSMainElementTest >> testEveryPageShowsInAWindow [
	"Laying out and drawing a page runs code the page tests never reach"

	| space |
	space := BlSpace new
		         host: BlHeadlessHost default;
		         extent: 1240 @ 860;
		         toTheme: FSTheme new;
		         yourself.
	[
		space root addChild: main.
		space
			show;
			settle.
		main pageTitles do: [ :each |
			main showPageTitled: each.
			space settle.
			self assert: main currentPageTitle equals: each.
			self assert: main shownPage width > 0 ] ] ensure: [ space close ]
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

	self assert: main pageTitles equals: #( 'Summary' 'Charts' 'Movements' 'Exchange' ).
	self assert: main currentPageTitle equals: 'Summary'.
	self assert: main shownPage class equals: FSSummaryPage
]

{ #category : 'tests' }
FSMainElementTest >> testStopListeningStopsEveryPage [

	main stopListening.
	self deny: finances hasListeners
]
