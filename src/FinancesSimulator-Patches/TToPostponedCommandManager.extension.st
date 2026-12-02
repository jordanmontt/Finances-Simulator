Extension { #name : 'TToPostponedCommandManager' }

{ #category : '*FinancesSimulator-Patches' }
TToPostponedCommandManager >> hasFinalStepCommand [
	"PATCH: Toplo v0.12.1 sends the deprecated Collection>>#notEmpty here, while a list is shown; see docs/PATCHES.md"

	^ self finalStepCommands isNotEmpty
]
