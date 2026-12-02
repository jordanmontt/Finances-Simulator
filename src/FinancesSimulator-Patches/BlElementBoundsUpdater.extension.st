Extension { #name : 'BlElementBoundsUpdater' }

{ #category : '*FinancesSimulator-Patches' }
BlElementBoundsUpdater >> hasChanges [
	"PATCH: Bloc v3.1.1 sends the deprecated Collection>>#notEmpty here, while a window lays its elements out; see docs/PATCHES.md"

	^ changes isNotEmpty
]
