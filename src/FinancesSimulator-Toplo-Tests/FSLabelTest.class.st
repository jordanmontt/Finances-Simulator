Class {
	#name : 'FSLabelTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'tests' }
FSLabelTest >> testALongTextBreaksIntoLinesWithinItsWidth [

	| label column space |
	label := FSLabel detail:
		         (String new: 40 withAll: $x) , ' and then many more words, enough to need a second line and a third one too'.
	label beWrapped.
	column := ToElement new
		          layout: BlLinearLayout vertical;
		          constraintsDo: [ :c |
			          c horizontal exact: 200.
			          c vertical fitContent ];
		          addChild: label;
		          yourself.
	space := BlSpace new
		         host: BlHeadlessHost default;
		         extent: 400 @ 400;
		         toTheme: FSTheme new;
		         yourself.
	space root addChild: column.
	[
		space
			show;
			settle.
		self assert: label width <= 200.
		self assert: label height > 40 ] ensure: [ space close ]
]

{ #category : 'tests' }
FSLabelTest >> testCaptionsAndDetailsUseTheAppSecondaryText [

	self assert: (FSLabel caption: 'Net worth') colorToken equals: #'fs-color-text-secondary'.
	self assert: (FSLabel detail: '≈ 22,163 USD') colorToken equals: #'fs-color-text-secondary'
]
