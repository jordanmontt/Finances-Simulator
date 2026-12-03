"
I am the FinancesSimulator app, drawn with Toplo. I load the user's finances from their data folder, save them after every change while my window is open, and stop when it closes.

Open me with: FSToploApplication open. Another folder: (FSToploApplication onFolder: aFileReference) run.
"
Class {
	#name : 'FSToploApplication',
	#superclass : 'Object',
	#instVars : [
		'finances',
		'store',
		'space',
		'main'
	],
	#category : 'FinancesSimulator-Toplo-Application',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Application'
}

{ #category : 'opening' }
FSToploApplication class >> defaultFolder [
	"The user's data lives outside the image and the repository"

	^ FileLocator documents / 'FinancesSimulator-data'
]

{ #category : 'opening' }
FSToploApplication class >> demo [
	"Try the app on made-up data; nothing is read or saved"

	^ FSToploDemoApplication new run
]

{ #category : 'opening' }
FSToploApplication class >> onFolder: aFileReference [

	^ self new setStore: (FSStore inFolder: aFileReference)
]

{ #category : 'opening' }
FSToploApplication class >> open [

	^ (self onFolder: self defaultFolder) run
]

{ #category : 'opening' }
FSToploApplication class >> worldMenuOn: aBuilder [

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

{ #category : 'running' }
FSToploApplication >> close [

	space isOpened ifTrue: [ space close ]
]

{ #category : 'accessing' }
FSToploApplication >> exportFolder [

	^ store folder / 'export'
]

{ #category : 'accessing' }
FSToploApplication >> finances [

	^ finances
]

{ #category : 'initialization' }
FSToploApplication >> host: aBlHost [
	"The host the window opens on; tests use a headless one"

	space host: aBlHost
]

{ #category : 'accessing' }
FSToploApplication >> importFolder [

	^ store folder / 'import'
]

{ #category : 'simulating' }
FSToploApplication >> inWindow: aBlock [
	"Do what aBlock does in the window's own process, as a click would, and wait until the window has settled"

	space deferAndSettle: aBlock
]

{ #category : 'initialization' }
FSToploApplication >> initialize [

	super initialize.
	space := BlSpace new
]

{ #category : 'accessing' }
FSToploApplication >> isOpen [

	^ space isOpened
]

{ #category : 'accessing' }
FSToploApplication >> newestBackup [
	"Answer the newest Money Manager backup copied to my import folder"

	| backups |
	backups := self importFolder exists
		           ifTrue: [ self importFolder filesMatching: '*.mmbak' ]
		           ifFalse: [ #(  ) ].
	backups ifEmpty: [
		^ FSInvalidInput signal:
			  'No Money Manager backup (.mmbak) in ' , self importFolder fullName
			  , '. Make one in Money Manager (Backup) and copy it there.' ].
	^ backups detectMax: [ :each | each modificationTime ]
]

{ #category : 'running' }
FSToploApplication >> openWindow [

	main := FSMainElement on: finances in: self.
	space
		title: self windowTitle;
		extent: 1240 @ 860;
		toTheme: FSTheme new.
	space root addChild: main.
	space addEventHandlerOn: BlSpaceClosedEvent doOnce: [ self windowClosed ].
	space show
]

{ #category : 'running' }
FSToploApplication >> run [
	"Load the finances, save them after every change, and open the window"

	finances := store load.
	store follow: finances.
	self openWindow
]

{ #category : 'accessing' }
FSToploApplication >> savesData [

	^ true
]

{ #category : 'initialization' }
FSToploApplication >> setStore: aStore [

	store := aStore
]

{ #category : 'accessing' }
FSToploApplication >> storageDescription [

	^ 'Your data is saved in ' , store folder fullName
]

{ #category : 'running' }
FSToploApplication >> windowClosed [
	"Stop redrawing and saving"

	main stopListening.
	store stopFollowing: finances
]

{ #category : 'accessing' }
FSToploApplication >> windowTitle [

	^ 'FinancesSimulator'
]
