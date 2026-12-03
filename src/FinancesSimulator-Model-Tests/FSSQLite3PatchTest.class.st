Class {
	#name : 'FSSQLite3PatchTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Model-Tests-Patches',
	#package : 'FinancesSimulator-Model-Tests',
	#tag : 'Patches'
}

{ #category : 'tests' }
FSSQLite3PatchTest >> testSQLite3StillLoadsNoTextReadingOnThisPharo [
	"Pharo-SQLite3 v2.2.8 reads text with SQLite3Library>>#stringFrom:at:, defined only in its packages for older Pharos: its baseline loads SQLite3-Pharo9 for Pharo 9 to 13. When this fails, the baseline covers this Pharo: remove our SQLite3Library>>#stringFrom:at: from FinancesSimulator-Patches"

	self deny: (PackageOrganizer default hasPackage: 'SQLite3-Pharo9')
]

{ #category : 'tests' }
FSSQLite3PatchTest >> testTextIsReadAsTyped [

	| connection |
	connection := SQLite3Connection openOn: ':memory:'.
	[
		connection execute: 'CREATE TABLE T (name TEXT)'.
		connection execute: 'INSERT INTO T VALUES (?)' with: #( 'Café 🍔' ).
		self assert: ((connection execute: 'SELECT name FROM T') onlyRow at: 'name') equals: 'Café 🍔' ] ensure: [ connection close ]
]
