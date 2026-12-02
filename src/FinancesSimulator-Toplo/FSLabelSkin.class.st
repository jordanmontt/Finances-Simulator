"
I colour an FSLabel with the theme token it names.
"
Class {
	#name : 'FSLabelSkin',
	#superclass : 'ToLabelSkin',
	#category : 'FinancesSimulator-Toplo-Look',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Look'
}

{ #category : 'event handling' }
FSLabelSkin >> enabledSkinEvent: anEvent [

	super enabledSkinEvent: anEvent.
	anEvent elementDo: [ :e | e foreground: (e valueOfTokenNamed: e colorToken) ]
]

{ #category : 'event handling' }
FSLabelSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e textAttributesBuilder foreground: (e valueOfTokenNamed: e colorToken).
		e isBold ifTrue: [ e textAttributesBuilder attribute: BlFontWeightAttribute bold ].
		e applyStyle ]
]
