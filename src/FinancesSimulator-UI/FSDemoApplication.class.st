"
I am the app on made-up data (FSDemoData), to try it without real data. Each time I open, the demo script makes the data again; I read and save nothing, and I forget the data when my last window closes.
"
Class {
	#name : 'FSDemoApplication',
	#superclass : 'FSApplication',
	#category : 'FinancesSimulator-UI-Application',
	#package : 'FinancesSimulator-UI',
	#tag : 'Application'
}

{ #category : 'initialization' }
FSDemoApplication >> initialize [

	super initialize.
	finances := FSFinances new
]

{ #category : 'windows' }
FSDemoApplication >> lastWindowClosed [
	"Forget the data"

	finances := FSFinances new
]

{ #category : 'testing' }
FSDemoApplication >> savesData [

	^ false
]

{ #category : 'running' }
FSDemoApplication >> start [
	"Make the data up again, and open the main window"

	finances := FSFinances new.
	FSDemoData fill: finances.
	self openMainWindow
]

{ #category : 'accessing' }
FSDemoApplication >> storageDescription [

	^ 'Demo: made-up data, nothing is saved'
]

{ #category : 'accessing' }
FSDemoApplication >> windowTitle [

	^ 'FinancesSimulator (demo, made-up data)'
]
