Extension { #name : 'SQLite3Library' }

{ #category : '*FinancesSimulator-Patches' }
SQLite3Library >> stringFrom: aStatement at: aColumn [
	"PATCH: Pharo-SQLite3 v2.2.8 defines me only for Pharo 7 to 13 (packages SQLite3-Pharo8 and SQLite3-Pharo9), so on Pharo 15 no text can be read. This is SQLite3-Pharo9's version: since Pharo 9, FFI decodes a String result from UTF-8. See docs/PATCHES.md"

	^ self apiColumnText: aStatement atColumn: aColumn
]
