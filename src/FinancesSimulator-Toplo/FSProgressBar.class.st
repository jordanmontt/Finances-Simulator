"
I am Toplo's progress bar with the colour of its filled part given as a theme token, so a goal reached can fill in green. Toplo's own bar always uses the primary colour.
"
Class {
	#name : 'FSProgressBar',
	#superclass : 'ToProgressBar',
	#instVars : [
		'barColorToken'
	],
	#category : 'FinancesSimulator-Toplo-Widgets',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Widgets'
}

{ #category : 'accessing' }
FSProgressBar >> barColorToken [

	^ barColorToken
]

{ #category : 'accessing' }
FSProgressBar >> barColorToken: aSymbol [

	barColorToken = aSymbol ifTrue: [ ^ self ].
	barColorToken := aSymbol.
	self requestNewSkin
]

{ #category : 'accessing' }
FSProgressBar >> initialize [

	super initialize.
	barColorToken := #'fs-color-goal'
]

{ #category : 'accessing' }
FSProgressBar >> newRawSkin [

	^ FSProgressBarSkin new
]
