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

{ #category : 'opening' }
FSApplication class >> demo [
	"Try the app on made-up data; nothing is read or saved"

	^ FSDemoApplication new run
]

{ #category : 'instance creation' }
FSApplication class >> onFolder: aFileReference [

	^ self new setStore: (FSStore inFolder: aFileReference)
]

{ #category : 'opening' }
FSApplication class >> open [

	^ (self onFolder: self defaultFolder) run
]

{ #category : 'world menu' }
FSApplication class >> worldMenuOn: aBuilder [

	<worldMenu>
	(aBuilder item: #FinancesSimulator)
		label: 'FinancesSimulator';
		order: 90;
		with: [
			(aBuilder item: #FinancesSimulatorOpen)
				label: 'Open';
				order: 1;
				help: 'Open the app on your data';
				action: [ self open ].
			(aBuilder item: #FinancesSimulatorDemo)
				label: 'Open the demo (made-up data)';
				order: 2;
				help: 'Try the app on made-up data; nothing is read or saved';
				action: [ self demo ] ]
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

{ #category : 'windows' }
FSApplication >> lastWindowClosed [
	"Stop saving"

	store stopFollowing: finances
]

{ #category : 'running' }
FSApplication >> openMainWindow [

	(FSMainPresenter newApplication: self model: finances) open
]

{ #category : 'testing' }
FSApplication >> savesData [

	^ true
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
	self openMainWindow
]

{ #category : 'accessing' }
FSApplication >> storageDescription [

	^ 'Your data is saved in ' , self dataFolder fullName
]

{ #category : 'windows' }
FSApplication >> windowClosed: aWindowPresenter [

	super windowClosed: aWindowPresenter.
	self windows ifEmpty: [ self lastWindowClosed ]
]

{ #category : 'accessing' }
FSApplication >> windowTitle [

	^ 'FinancesSimulator'
]
