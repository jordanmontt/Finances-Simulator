"
I lay out the text of a wrapped FSLabel (#beWrapped): its words flow onto as many lines as the label's width needs.

PATCH: Toplo v0.12.1's multi-line label already flows the words of each line, but makes itself and its lines as wide as their content, so they never break. I make them as wide as the label. See docs/PATCHES.md.
"
Class {
	#name : 'FSWrappingLabelInnerElement',
	#superclass : 'ToLabelMultiLineInnerElement',
	#category : 'FinancesSimulator-Toplo-Widgets',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Widgets'
}

{ #category : 'initialization' }
FSWrappingLabelInnerElement >> initialize [

	super initialize.
	self hMatchParent
]

{ #category : 'initialization' }
FSWrappingLabelInnerElement >> newLineElement [

	^ super newLineElement
		  hMatchParent;
		  yourself
]
