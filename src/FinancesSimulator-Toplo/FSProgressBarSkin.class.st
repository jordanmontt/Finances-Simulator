"
I fill an FSProgressBar with the colour of the token it names, a little thicker than Toplo's bar.
"
Class {
	#name : 'FSProgressBarSkin',
	#superclass : 'ToProgressBarSkin',
	#category : 'FinancesSimulator-Toplo-Look',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Look'
}

{ #category : 'event handling' }
FSProgressBarSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e progressBar background: (e valueOfTokenNamed: e barColorToken).
		e progressBar height: 8.
		e remainingBar height: 8 ]
]
