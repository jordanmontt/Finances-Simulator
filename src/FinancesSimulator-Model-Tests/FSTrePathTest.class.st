"
I check how a TRE path moves year after year.
"
Class {
	#name : 'FSTrePathTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Model-Tests-Loans',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Loans'
}

{ #category : 'tests' }
FSTrePathTest >> testRiseStopsAtTheCeiling [

	| path |
	path := FSTrePath
		        named: 'TRE rises 1 point a year, up to 8 %'
		        startingAt: 383 / 10000
		        risingEveryYear: 1 / 100
		        upTo: 8 / 100.
	self assert: (path treInYear: 0) equals: 383 / 10000.
	self assert: (path treInYear: 4) equals: 783 / 10000.
	self assert: (path treInYear: 5) equals: 8 / 100.
	self assert: (path treInYear: 19) equals: 8 / 100
]

{ #category : 'tests' }
FSTrePathTest >> testStayingPathNeverMoves [

	| path |
	path := FSTrePath
		        named: 'TRE stays at 3.83 %'
		        startingAt: 383 / 10000
		        risingEveryYear: 0
		        upTo: 383 / 10000.
	self assert: (path treInYear: 0) equals: 383 / 10000.
	self assert: (path treInYear: 19) equals: 383 / 10000
]
