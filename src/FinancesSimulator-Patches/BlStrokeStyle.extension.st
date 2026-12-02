Extension { #name : 'BlStrokeStyle' }

{ #category : '*FinancesSimulator-Patches' }
BlStrokeStyle >> isDashed [
	"PATCH: Bloc v3.1.0 sends the deprecated Collection>>#notEmpty here, every time a chart's grid is drawn; see docs/PATCHES.md"

	^ dashArray isNotEmpty
]
