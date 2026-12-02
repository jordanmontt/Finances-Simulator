"
I load FinancesSimulator. The default group loads the model, the UI and all tests.
"
Class {
	#name : 'BaselineOfFinancesSimulator',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfFinancesSimulator',
	#package : 'BaselineOfFinancesSimulator'
}

{ #category : 'baselines' }
BaselineOfFinancesSimulator >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'FinancesSimulator-Model';
			package: 'FinancesSimulator-Model-Tests' with: [ spec requires: #( 'FinancesSimulator-Model' ) ];
			package: 'FinancesSimulator-Model-AcceptanceTests' with: [ spec requires: #( 'FinancesSimulator-Model-Tests' ) ].
		spec
			group: 'Core' with: #( 'FinancesSimulator-Model' );
			group: 'Tests' with: #( 'FinancesSimulator-Model-Tests' 'FinancesSimulator-Model-AcceptanceTests' );
			group: 'default' with: #( 'Core' 'Tests' ) ]
]
