Extension { #name : 'BlElement' }

{ #category : '*FinancesSimulator-Patches' }
BlElement >> hasChildren [
	"PATCH: Bloc v3.1.0 sends the deprecated Collection>>#notEmpty here, which fails every test that hovers a chart; see docs/PATCHES.md"

	<return: #Boolean>
	^ self children isNotEmpty
]
