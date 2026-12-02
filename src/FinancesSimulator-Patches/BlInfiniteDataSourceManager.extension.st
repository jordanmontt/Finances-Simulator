Extension { #name : 'BlInfiniteDataSourceManager' }

{ #category : '*FinancesSimulator-Patches' }
BlInfiniteDataSourceManager >> onItemRangeChanged: aPositionStart itemCount: anItemCount [
	"PATCH: Bloc v3.1.1 sends the deprecated Collection>>#notEmpty here, whenever a list's data changes; see docs/PATCHES.md"

	<return: #Boolean>
	anItemCount < 1 ifTrue: [ ^ false ].
	pendingCommands add: (BlInfiniteDataSourceUpdateCommand new
			 positionStart: aPositionStart;
			 itemCount: anItemCount;
			 yourself).
	^ pendingCommands isNotEmpty
]

{ #category : '*FinancesSimulator-Patches' }
BlInfiniteDataSourceManager >> onItemRangeInserted: aPositionStart itemCount: anItemCount [
	"PATCH: Bloc v3.1.1 sends the deprecated Collection>>#notEmpty here, whenever a list's data changes; see docs/PATCHES.md"

	<return: #Boolean>
	anItemCount < 1 ifTrue: [ ^ false ].
	pendingCommands add: (BlInfiniteDataSourceAddCommand new
			positionStart: aPositionStart;
			itemCount: anItemCount).
	^ pendingCommands isNotEmpty
]

{ #category : '*FinancesSimulator-Patches' }
BlInfiniteDataSourceManager >> onItemRangeRemoved: aPositionStart itemCount: anItemCount [
	"PATCH: Bloc v3.1.1 sends the deprecated Collection>>#notEmpty here, whenever a list's data changes; see docs/PATCHES.md"

	<return: #Boolean>
	anItemCount < 1 ifTrue: [ ^ false ].
	pendingCommands add: (BlInfiniteDataSourceRemoveCommand new
		positionStart: aPositionStart;
		itemCount: anItemCount;
		yourself).
	^ pendingCommands isNotEmpty
]
