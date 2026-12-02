"
I draw an element of the app as a warning: an amber background with an amber border and rounded corners, from the theme's tokens. The warnings of the Exchange page and the marks on their invoices use me.
"
Class {
	#name : 'FSWarningSkin',
	#superclass : 'ToRawSkin',
	#category : 'FinancesSimulator-Toplo-Look',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Look'
}

{ #category : 'event handling' }
FSWarningSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e background: (e valueOfTokenNamed: #'fs-color-warning').
		e border: (BlBorder paint: (e valueOfTokenNamed: #'fs-color-warning-border') width: 1).
		e geometry: (BlRoundedRectangleGeometry cornerRadius: (e valueOfTokenNamed: #'border-radius-LG')) ]
]
