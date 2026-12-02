"
I draw an element of the app as a card: a light background with rounded corners, from the theme's tokens.
"
Class {
	#name : 'FSCardSkin',
	#superclass : 'ToRawSkin',
	#category : 'FinancesSimulator-Toplo-Look',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Look'
}

{ #category : 'event handling' }
FSCardSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e background: (e valueOfTokenNamed: #'fs-color-card').
		e geometry: (BlRoundedRectangleGeometry cornerRadius: (e valueOfTokenNamed: #'border-radius-LG')) ]
]
