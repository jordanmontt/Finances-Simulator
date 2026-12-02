"
I draw the navigation of the window on its own background, from the theme's tokens.
"
Class {
	#name : 'FSNavigationSkin',
	#superclass : 'ToRawSkin',
	#category : 'FinancesSimulator-Toplo-Look',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Look'
}

{ #category : 'event handling' }
FSNavigationSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e | e background: (e valueOfTokenNamed: #'fs-color-navigation') ]
]
