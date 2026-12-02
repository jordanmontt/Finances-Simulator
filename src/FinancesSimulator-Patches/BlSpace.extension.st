Extension { #name : 'BlSpace' }

{ #category : '*FinancesSimulator-Patches' }
BlSpace >> hasDirtyElements [
	"PATCH: Bloc v3.1.0 sends the deprecated Collection>>#notEmpty here; see docs/PATCHES.md"

	^ elementsNeedingPaint isNotEmpty
]
