"
I am the Toplo app on made-up data (FSDemoData), to try it without real data. Each time I open, the demo script makes the data again; I read and save nothing, and I forget the data when my window closes.
"
Class {
	#name : 'FSToploDemoApplication',
	#superclass : 'FSToploApplication',
	#category : 'FinancesSimulator-Toplo-Application',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Application'
}

{ #category : 'running' }
FSToploDemoApplication >> initialize [

	super initialize.
	finances := FSFinances new
]

{ #category : 'accessing' }
FSToploDemoApplication >> ratesDescription [

	^ 'The demo makes its rates up'
]

{ #category : 'running' }
FSToploDemoApplication >> run [
	"Make the data up again, and open the window"

	finances := FSFinances new.
	FSDemoData fill: finances.
	self openWindow
]

{ #category : 'running' }
FSToploDemoApplication >> savesData [

	^ false
]

{ #category : 'accessing' }
FSToploDemoApplication >> storageDescription [

	^ 'Demo: made-up data, nothing is saved'
]

{ #category : 'running' }
FSToploDemoApplication >> windowClosed [
	"Stop redrawing, and forget the data"

	main stopListening.
	finances := FSFinances new
]

{ #category : 'running' }
FSToploDemoApplication >> windowTitle [

	^ 'FinancesSimulator (demo, made-up data)'
]
