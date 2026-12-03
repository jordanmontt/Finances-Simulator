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
		spec baseline: 'SQLite3' with: [
			spec
				loads: #( 'Core' );
				repository: 'github://pharo-rdbms/Pharo-SQLite3:v2.2.8/src' ].
		spec
			package: 'FinancesSimulator-Patches' with: [ spec requires: #( 'BlocPlotter' 'Toplo' 'SQLite3' ) ];
			package: 'FinancesSimulator-Model' with: [ spec requires: #( 'SQLite3' 'FinancesSimulator-Patches' ) ];
			package: 'FinancesSimulator-Model-Tests' with: [ spec requires: #( 'FinancesSimulator-Model' ) ];
			package: 'FinancesSimulator-Model-AcceptanceTests' with: [ spec requires: #( 'FinancesSimulator-Model-Tests' ) ];
			package: 'FinancesSimulator-Toplo'
			with: [ spec requires: #( 'FinancesSimulator-Model' 'BlocPlotter' 'Toplo' 'FinancesSimulator-Patches' ) ];
			package: 'FinancesSimulator-Toplo-Tests'
			with: [ spec requires: #( 'FinancesSimulator-Toplo' 'FinancesSimulator-Model-Tests' ) ].
		spec
			group: 'Core' with: #( 'FinancesSimulator-Model' );
			group: 'UI' with: #( 'FinancesSimulator-Toplo' );
			group: 'Tests'
			with: #( 'FinancesSimulator-Model-Tests' 'FinancesSimulator-Model-AcceptanceTests' 'FinancesSimulator-Toplo-Tests' );
			group: 'default' with: #( 'Core' 'UI' 'Tests' ) ]
]
