"
I am the FinancesSimulator app. I load the user's finances from their data folder, save them after every change while my window is open, and open the main window.

Open me with: FSApplication open. The data folder is Documents/FinancesSimulator-data; another one is opened with (FSApplication onFolder: aFileReference) run.
"
Class {
	#name : 'FSApplication',
	#superclass : 'SpApplication',
	#instVars : [
		'finances',
		'store',
		'windowTitle'
	],
	#category : 'FinancesSimulator-UI-Application',
	#package : 'FinancesSimulator-UI',
	#tag : 'Application'
}

{ #category : 'accessing' }
FSApplication class >> defaultFolder [
	"The user's data lives outside the image and the repository"

	^ FileLocator documents / 'FinancesSimulator-data'
]

{ #category : 'opening' }
FSApplication class >> demo [

	^ self demoApplication run
]

{ #category : 'instance creation' }
FSApplication class >> demoApplication [
	"An application on made-up data kept in memory: nothing is read from or written to the user's data folder"

	| folder finances |
	folder := FileSystem memory root / 'demo'.
	finances := FSFinances new.
	FSDemoData fill: finances.
	(FSStore inFolder: folder) save: finances.
	^ (self onFolder: folder)
		  beDemo;
		  yourself
]

{ #category : 'instance creation' }
FSApplication class >> onFolder: aFileReference [

	^ self new setStore: (FSStore inFolder: aFileReference)
]

{ #category : 'opening' }
FSApplication class >> open [

	^ (self onFolder: self defaultFolder) run
]

{ #category : 'initialization' }
FSApplication >> beDemo [

	windowTitle := 'FinancesSimulator (demo, made-up data)'
]

{ #category : 'accessing' }
FSApplication >> dataFolder [

	^ store folder
]

{ #category : 'accessing' }
FSApplication >> exportFolder [

	^ self dataFolder / 'export'
]

{ #category : 'accessing' }
FSApplication >> finances [

	^ finances
]

{ #category : 'initialization' }
FSApplication >> setStore: aStore [

	store := aStore.
	windowTitle := 'FinancesSimulator'
]

{ #category : 'running' }
FSApplication >> start [
	"Load the finances, save them after every change, and open the main window"

	finances := store load.
	store follow: finances.
	(FSMainPresenter newApplication: self model: finances) open
]

{ #category : 'windows' }
FSApplication >> windowClosed: aWindowPresenter [
	"Stop saving once the last window is closed"

	super windowClosed: aWindowPresenter.
	self windows ifEmpty: [ store stopFollowing: finances ]
]

{ #category : 'accessing' }
FSApplication >> windowTitle [

	^ windowTitle
]
