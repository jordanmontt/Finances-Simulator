"
I am the whole window: the navigation on the left, one button per page, and the page chosen on the right. The Summary is shown first.
"
Class {
	#name : 'FSMainElement',
	#superclass : 'ToElement',
	#instVars : [
		'finances',
		'pages',
		'navigationButtons',
		'content',
		'currentPage'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'instance creation' }
FSMainElement class >> on: aFinances in: anApplication [

	^ self new setFinances: aFinances application: anApplication
]

{ #category : 'instance creation' }
FSMainElement class >> pageClasses [
	"The pages, in the order of the navigation"

	^ {
		  FSSummaryPage.
		  FSChartsPage.
		  FSMovementsPage.
		  FSExchangePage.
		  FSPlanPage.
		  FSLoanPage.
		  FSSettingsPage }
]

{ #category : 'pages' }
FSMainElement >> currentPageTitle [

	^ currentPage class title
]

{ #category : 'initialization' }
FSMainElement >> initialize [

	super initialize.
	self
		layout: BlLinearLayout horizontal;
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ]
]

{ #category : 'pages' }
FSMainElement >> navigationButtonTitled: aTitle [

	^ navigationButtons at: (self pageTitles indexOf: aTitle)
]

{ #category : 'initialization' }
FSMainElement >> newNavigation [

	^ ToElement new
		  layout: (BlLinearLayout vertical interspace: 4);
		  padding: (BlInsets
			   top: 18
			   left: 12
			   bottom: 18
			   right: 12);
		  constraintsDo: [ :c |
			  c horizontal exact: 180.
			  c vertical matchParent ];
		  addChild: ((FSLabel heading: 'FinancesSimulator')
			   margin: (BlInsets
				    top: 0
				    left: 6
				    bottom: 14
				    right: 0);
			   yourself);
		  addChildren: navigationButtons;
		  defaultSkin: FSNavigationSkin new;
		  yourself
]

{ #category : 'initialization' }
FSMainElement >> newNavigationButtonFor: aPage [

	^ ToToggleButton new
		  labelText: aPage class title;
		  constraintsDo: [ :c | c horizontal matchParent ];
		  clickAction: [ self showPage: aPage ];
		  yourself
]

{ #category : 'pages' }
FSMainElement >> pageTitles [

	^ pages collect: [ :each | each class title ]
]

{ #category : 'pages' }
FSMainElement >> refreshPages [
	"After a change that is not one of the finances, such as rates that could not be downloaded"

	pages do: [ :each | each refresh ]
]

{ #category : 'initialization' }
FSMainElement >> setFinances: aFinances application: anApplication [

	finances := aFinances.
	pages := self class pageClasses collect: [ :each | each on: finances in: anApplication ].
	navigationButtons := pages collect: [ :each | self newNavigationButtonFor: each ].
	ToCheckableGroup new registerAll: navigationButtons.
	content := ToElement new
		           layout: BlFrameLayout new;
		           constraintsDo: [ :c |
			           c horizontal matchParent.
			           c vertical matchParent ];
		           yourself.
	self addChildren: {
		self newNavigation.
		content }.
	self showPage: pages first
]

{ #category : 'pages' }
FSMainElement >> showPage: aPage [

	currentPage := aPage.
	content
		removeChildren;
		addChild: aPage.
	(navigationButtons at: (pages indexOf: aPage)) checked: true
]

{ #category : 'pages' }
FSMainElement >> showPageTitled: aTitle [

	self showPage: (pages detect: [ :each | each class title = aTitle ])
]

{ #category : 'pages' }
FSMainElement >> shownPage [

	^ content children first
]

{ #category : 'pages' }
FSMainElement >> stopListening [

	pages do: [ :each | each stopListening ]
]
