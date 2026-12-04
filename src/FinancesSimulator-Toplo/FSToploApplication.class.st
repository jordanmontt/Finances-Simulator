"
I am the FinancesSimulator app, drawn with Toplo. I load the user's finances from their data folder, save them after every change while my window is open, and stop when it closes.

When I open, I use the BCB's rates downloaded last time, and download them again in my one background process (ratesUpdater), so the window opens at once even offline; what it downloads comes back to the window's process through the space's tasks. Closing the window stops it.

Open me with: FSToploApplication open. Another folder: (FSToploApplication onFolder: aFileReference) run.
"
Class {
	#name : 'FSToploApplication',
	#superclass : 'Object',
	#instVars : [
		'finances',
		'store',
		'space',
		'main',
		'ratesDownload',
		'ratesUpdater',
		'ratesDescription'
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

{ #category : 'rates' }
FSToploApplication >> dayNameOf: aDate [
	"Like 3 Dec 2026"

	^ aDate dayOfMonth printString , ' ' , (aDate monthName first: 3) , ' ' , aDate year printString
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
	space := BlSpace new.
	ratesDownload := FSBcbRatesDownload new.
	ratesDescription := 'No BCB rates yet'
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

{ #category : 'accessing' }
FSToploApplication >> ratesDescription [
	"Up to which day the BCB's rates go, and why they could not be updated"

	^ ratesDescription
]

{ #category : 'initialization' }
FSToploApplication >> ratesDownload: aBcbRatesDownload [
	"Where the BCB's rates come from; tests use one without the network"

	ratesDownload := aBcbRatesDownload
]

{ #category : 'accessing' }
FSToploApplication >> ratesFile [

	^ store folder / 'bcb-rates.csv'
]

{ #category : 'rates' }
FSToploApplication >> ratesNotUpdated: aString [
	"Keep the rates of last time, and say why they are not today's"

	ratesDescription := ratesDescription , '. They could not be '
	                    , (finances referenceRates ifEmpty: [ 'downloaded' ] ifNotEmpty: [ 'updated' ]) , ': ' , aString.
	main refreshPages
]

{ #category : 'running' }
FSToploApplication >> run [
	"Load the finances, save them after every change, open the window, and update the BCB's rates"

	finances := store load.
	self ratesFile exists ifTrue: [ self useRates: (FSBcbRates ratesIn: self ratesFile contents) ].
	store follow: finances.
	self openWindow.
	ratesUpdater := [ self updateRates ] forkAt: Processor userBackgroundPriority named: 'FinancesSimulator: BCB rates'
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

{ #category : 'rates' }
FSToploApplication >> updateRates [
	"In my background process: download the rates, keep them, and give them to the finances in the window's process"

	| contents rates |
	[
		contents := ratesDownload contents.
		rates := FSBcbRates ratesIn: contents ]
		on: NetworkError , ZnHttpUnsuccessful , FSInvalidInput
		do: [ :error | ^ space enqueueTask: (BlTaskAction new action: [ self ratesNotUpdated: error messageText ]) ].
	self ratesFile
		ensureDelete;
		writeStreamDo: [ :stream | stream nextPutAll: contents ].
	space enqueueTask: (BlTaskAction new action: [ self useRates: rates ])
]

{ #category : 'rates' }
FSToploApplication >> useRates: someRates [

	ratesDescription := someRates
		                    ifEmpty: [ 'No BCB rates yet' ]
		                    ifNotEmpty: [ 'BCB rates up to ' , (self dayNameOf: (someRates detectMax: [ :each | each date ]) date) ].
	finances referenceRates: someRates
]

{ #category : 'running' }
FSToploApplication >> windowClosed [
	"Stop redrawing, saving and downloading"

	ratesUpdater terminate.
	main stopListening.
	store stopFollowing: finances
]

{ #category : 'accessing' }
FSToploApplication >> windowTitle [

	^ 'FinancesSimulator'
]
