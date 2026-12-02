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
		spec baseline: 'BlocPlotter' with: [
			spec
				loads: #( 'Core' );
				repository: 'github://pharo-graphics/Bloc-Plotter:v0.5.1/src' ].
		spec baseline: 'Toplo' with: [ spec repository: 'github://pharo-graphics/Toplo:v0.12.1/src' ].
		spec
			package: 'FinancesSimulator-Model';
			package: 'FinancesSimulator-Model-Tests' with: [ spec requires: #( 'FinancesSimulator-Model' ) ];
			package: 'FinancesSimulator-Model-AcceptanceTests' with: [ spec requires: #( 'FinancesSimulator-Model-Tests' ) ];
			package: 'FinancesSimulator-Patches' with: [ spec requires: #( 'BlocPlotter' 'Toplo' ) ];
			package: 'FinancesSimulator-UI'
			with: [ spec requires: #( 'FinancesSimulator-Model' 'BlocPlotter' 'FinancesSimulator-Patches' ) ];
			package: 'FinancesSimulator-UI-Tests' with: [ spec requires: #( 'FinancesSimulator-UI' 'FinancesSimulator-Model-Tests' ) ];
			package: 'FinancesSimulator-Toplo'
			with: [ spec requires: #( 'FinancesSimulator-Model' 'BlocPlotter' 'Toplo' 'FinancesSimulator-Patches' ) ];
			package: 'FinancesSimulator-Toplo-Tests' with: [ spec requires: #( 'FinancesSimulator-Toplo' 'FinancesSimulator-UI-Tests' ) ].
		spec
			group: 'Core' with: #( 'FinancesSimulator-Model' );
			group: 'UI' with: #( 'FinancesSimulator-UI' 'FinancesSimulator-Toplo' );
			group: 'Tests'
			with: #( 'FinancesSimulator-Model-Tests' 'FinancesSimulator-Model-AcceptanceTests' 'FinancesSimulator-UI-Tests'
				   'FinancesSimulator-Toplo-Tests' );
			group: 'default' with: #( 'Core' 'UI' 'Tests' ) ]
]
