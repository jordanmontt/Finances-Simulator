"
I am the state of the emergency fund: its target (some months of the average spend in bolivianos) and how much of the net worth is set aside for it. The fund is filled first, so saved is the net worth up to the target. It is a reserved part of the net worth, not an account. The net worth in other currencies counts converted: my estimate says at which rates.
"
Class {
	#name : 'FSEmergencyFund',
	#superclass : 'Object',
	#instVars : [
		'target',
		'saved',
		'estimate'
	],
	#category : 'FinancesSimulator-Model-Planning',
	#package : 'FinancesSimulator-Model',
	#tag : 'Planning'
}

{ #category : 'instance creation' }
FSEmergencyFund class >> target: aMoney saved: anotherMoney estimate: anEstimate [

	^ self new setTarget: aMoney saved: anotherMoney estimate: anEstimate
]

{ #category : 'accessing' }
FSEmergencyFund >> estimate [

	^ estimate
]

{ #category : 'testing' }
FSEmergencyFund >> isComplete [

	^ saved >= target
]

{ #category : 'accessing' }
FSEmergencyFund >> missing [

	^ target - saved
]

{ #category : 'accessing' }
FSEmergencyFund >> progress [
	"Answer the part of the target that is saved, from 0 to 1"

	target isZero ifTrue: [ ^ 1 ].
	^ saved ratioTo: target
]

{ #category : 'accessing' }
FSEmergencyFund >> saved [

	^ saved
]

{ #category : 'initialization' }
FSEmergencyFund >> setTarget: aMoney saved: anotherMoney estimate: anEstimate [

	target := aMoney.
	saved := anotherMoney.
	estimate := anEstimate
]

{ #category : 'accessing' }
FSEmergencyFund >> target [

	^ target
]
