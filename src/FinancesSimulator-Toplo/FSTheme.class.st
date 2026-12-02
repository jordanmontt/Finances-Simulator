"
I am the app's look: Toplo's raw theme plus the colours of the app's own parts (cards, the navigation, gains and losses), as tokens. The skins of the app's elements read them.
"
Class {
	#name : 'FSTheme',
	#superclass : 'ToRawTheme',
	#category : 'FinancesSimulator-Toplo-Look',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Look'
}

{ #category : 'accessing' }
FSTheme class >> canBeDefault [
	"Only the app uses me"

	^ false
]

{ #category : 'accessing' }
FSTheme class >> defaultTokenProperties [
	"Toplo's tokens, plus the colours of the app's own parts"

	^ super defaultTokenProperties , {
		  (ToTokenProperty name: #'background-color' value: (Color fromHexString: 'FFFFFF')).
		  (ToTokenProperty name: #'fs-color-card' value: (Color fromHexString: 'F3F5F8')).
		  (ToTokenProperty name: #'fs-color-navigation' value: (Color fromHexString: 'EEF1F5')).
		  (ToTokenProperty name: #'fs-color-text-secondary' value: (Color fromHexString: '1F2937')).
		  (ToTokenProperty name: #'fs-color-gain' value: (Color fromHexString: '1E8449')).
		  (ToTokenProperty name: #'fs-color-loss' value: (Color fromHexString: 'C0392B')).
		  (ToTokenProperty name: #'fs-color-goal' value: (Color fromHexString: '2E7D9A')).
		  (ToTokenProperty name: #'fs-color-goal-reached' value: (Color fromHexString: '1E8449')).
		  (ToTokenProperty name: #'fs-color-warning' value: (Color fromHexString: 'FFF4E0')).
		  (ToTokenProperty name: #'fs-color-warning-border' value: (Color fromHexString: 'D9A441')).
		  (ToTokenProperty name: #'fs-color-warning-text' value: (Color fromHexString: '3D2700')) }
]

{ #category : 'accessing' }
FSTheme class >> label [

	^ 'FinancesSimulator'
]
