"
I am the FinancesSimulator app. I load the user's finances from their data folder, save them after every change while my window is open, and open the main window.

Open me with: FSApplication open. The data folder is Documents/FinancesSimulator-data; another one is opened with (FSApplication onFolder: aFileReference) run.
"
Class {
	#name : 'FSApplication',
	#superclass : 'SpApplication',
	#instVars : [
		'finances',
		'store'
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

{ #category : 'instance creation' }
FSApplication class >> onFolder: aFileReference [

	^ self new setStore: (FSStore inFolder: aFileReference)
]

{ #category : 'opening' }
FSApplication class >> open [

	^ (self onFolder: self defaultFolder) run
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

	store := aStore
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
