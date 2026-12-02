"
I read the numbers and dates the user types into exact values. Numbers may use the Bolivian style of the bank's invoices (138.084,00 and 13,01027) or a dot as decimal separator (138084.00); they become exact ScaledDecimals, never Floats. Dates may be ISO (2026-11-30) or day/month/year (30/11/2026).

Text I cannot read signals FSInvalidInput, whose message the forms show.
"
Class {
	#name : 'FSInputParser',
	#superclass : 'Object',
	#category : 'FinancesSimulator-Model-Input',
	#package : 'FinancesSimulator-Model',
	#tag : 'Input'
}

{ #category : 'parsing' }
FSInputParser >> dateFrom: aString [

	| text parts year month day |
	text := aString trimBoth.
	(text matchesRegex: '[0-9]+-[0-9]+-[0-9]+')
		ifTrue: [
			parts := (text substrings: '-') collect: [ :each | each asInteger ].
			year := parts first.
			month := parts second.
			day := parts third ]
		ifFalse: [
			(text matchesRegex: '[0-9]+/[0-9]+/[0-9]+') ifFalse: [ self invalidDate: aString ].
			parts := (text substrings: '/') collect: [ :each | each asInteger ].
			day := parts first.
			month := parts second.
			year := parts third ].
	(year >= 1000 and: [ (month between: 1 and: 12) and: [ day between: 1 and: (Date daysInMonth: month forYear: year) ] ]) ifFalse: [
		self invalidDate: aString ].
	^ Date year: year month: month day: day
]

{ #category : 'parsing' }
FSInputParser >> decimalFrom: aString [

	| text negative digits point fraction integer |
	text := aString trimBoth.
	(text includes: $,) ifTrue: [ text := (text copyWithout: $.) copyReplaceAll: ',' with: '.' ].
	(text matchesRegex: '-?[0-9]+(\.[0-9]+)?') ifFalse: [ FSInvalidInput signal: '"' , aString trimBoth , '" is not a number' ].
	negative := text first = $-.
	digits := negative
		          ifTrue: [ text allButFirst ]
		          ifFalse: [ text ].
	point := digits indexOf: $..
	point = 0 ifTrue: [
		integer := digits asInteger.
		^ negative
			  ifTrue: [ integer negated ]
			  ifFalse: [ integer ] ].
	fraction := digits allButFirst: point.
	integer := ((digits first: point - 1) , fraction) asInteger / (10 raisedTo: fraction size) asScaledDecimal: fraction size.
	^ negative
		  ifTrue: [ integer negated ]
		  ifFalse: [ integer ]
]

{ #category : 'private' }
FSInputParser >> invalidDate: aString [

	FSInvalidInput signal: '"' , aString trimBoth , '" is not a date like 2026-11-30 or 30/11/2026'
]

{ #category : 'private' }
FSInputParser >> invalidMonth: aString [

	FSInvalidInput signal: '"' , aString trimBoth , '" is not a month like 2026-10 or 10/2026'
]

{ #category : 'parsing' }
FSInputParser >> listFrom: aString [

	^ ((aString substrings: ',') collect: [ :each | each trimBoth ]) reject: [ :each | each isEmpty ]
]

{ #category : 'parsing' }
FSInputParser >> monthFrom: aString [

	| text parts year month |
	text := aString trimBoth.
	(text matchesRegex: '[0-9]+-[0-9]+')
		ifTrue: [
			parts := (text substrings: '-') collect: [ :each | each asInteger ].
			year := parts first.
			month := parts second ]
		ifFalse: [
			(text matchesRegex: '[0-9]+/[0-9]+') ifFalse: [ self invalidMonth: aString ].
			parts := (text substrings: '/') collect: [ :each | each asInteger ].
			month := parts first.
			year := parts second ].
	(year >= 1000 and: [ month between: 1 and: 12 ]) ifFalse: [ self invalidMonth: aString ].
	^ Month year: year month: month
]

{ #category : 'parsing' }
FSInputParser >> wholeNumberFrom: aString [
	"Answer a whole number of zero or more"

	| text |
	text := aString trimBoth.
	(text matchesRegex: '[0-9]+') ifFalse: [ FSInvalidInput signal: '"' , text , '" is not a whole number' ].
	^ text asInteger
]
