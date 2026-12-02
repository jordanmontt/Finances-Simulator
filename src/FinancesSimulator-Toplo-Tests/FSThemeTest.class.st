"
Checks that the app's colours are readable: text against the backgrounds it is drawn on, measured with the WCAG contrast ratio.
"
Class {
	#name : 'FSThemeTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'helpers' }
FSThemeTest >> colorOfToken: aSymbol [

	^ (FSTheme defaultTokenProperties detect: [ :p | p name = aSymbol ]) value
]

{ #category : 'helpers' }
FSThemeTest >> contrastOf: aColor on: anotherColor [
	"The WCAG contrast ratio, from 1 (none) to 21 (black on white)"

	| lighter darker |
	lighter := (self luminanceOf: aColor) max: (self luminanceOf: anotherColor).
	darker := (self luminanceOf: aColor) min: (self luminanceOf: anotherColor).
	^ lighter + 0.05 / (darker + 0.05)
]

{ #category : 'helpers' }
FSThemeTest >> luminanceOf: aColor [
	"WCAG relative luminance of an opaque sRGB colour"

	| linear |
	linear := [ :c |
		          c <= 0.04045
			          ifTrue: [ c / 12.92 ]
			          ifFalse: [ c + 0.055 / 1.055 raisedTo: 2.4 ] ].
	^ 0.2126 * (linear value: aColor red) + (0.7152 * (linear value: aColor green)) + (0.0722 * (linear value: aColor blue))
]

{ #category : 'tests' }
FSThemeTest >> testSecondaryTextIsOpaque [
	"An opaque colour has the same contrast on every background"

	self assert: (self colorOfToken: #'fs-color-text-secondary') alpha equals: 1
]

{ #category : 'tests' }
FSThemeTest >> testSecondaryTextIsReadableOnTheBackgrounds [
	"WCAG AA asks 4.5:1 for normal text and AAA 7:1; captions and details are small, so ask more"

	#( #'fs-color-card' #'fs-color-navigation' #'background-color' ) do: [ :background |
		self assert: (self contrastOf: (self colorOfToken: #'fs-color-text-secondary') on: (self colorOfToken: background)) >= 12 ]
]

{ #category : 'tests' }
FSThemeTest >> testWarningTextIsReadableOnItsBackground [

	self assert: (self contrastOf: (self colorOfToken: #'fs-color-warning-text') on: (self colorOfToken: #'fs-color-warning')) >= 12
]
