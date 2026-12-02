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
			package: 'FinancesSimulator-Model-Tests' with: [ spec requires: #( 'FinancesSimulator-Model' ) ].
		spec
			group: 'Core' with: #( 'FinancesSimulator-Model' );
			group: 'Tests' with: #( 'FinancesSimulator-Model-Tests' );
			group: 'default' with: #( 'Core' 'Tests' ) ]
]
