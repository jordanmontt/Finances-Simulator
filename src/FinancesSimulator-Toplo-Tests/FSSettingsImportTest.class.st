"
I test the Settings page's import from Money Manager. My data folder is a temporary folder on disk, deleted after each test: SQLite reads backups only from real files, not from FileSystem memory.
"
Class {
	#name : 'FSSettingsImportTest',
	#superclass : 'FSPageTest',
	#instVars : [
		'folder',
		'application',
		'settings'
	],
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'running' }
FSSettingsImportTest >> setUp [

	super setUp.
	folder := FileLocator temp / ('FSSettingsImportTest-' , UUID new asString).
	application := FSToploApplication onFolder: folder.
	settings := FSSettingsPage on: finances in: application.
	self showInWindow: settings
]

{ #category : 'running' }
FSSettingsImportTest >> tearDown [

	self closeWindowOf: settings.
	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
FSSettingsImportTest >> testImportsTheNewestBackupOfTheImportFolder [

	self writeBackup: 'old.mmbak' with: [ :backup | backup addAccount: 'Old account' currency: 'BOB' ].
	"Files keep their modification time to the second on some disks"
	(Delay forMilliseconds: 1100) wait.
	self writeBackup: 'MM(01-12-2026-120000).mmbak' with: [ :backup |
		backup
			addAccount: 'BISA' currency: 'BOB';
			addAccount: 'Cash' currency: 'EUR';
			addCategory: 'Food';
			addExpenseOn: '2026-11-30'
			account: 'BISA'
			amount: 12.5
			category: 'Food'
			note: 'Bread';
			addExpenseOn: '2026-11-30'
			account: 'Cash'
			amount: 1.5
			category: 'Food'
			note: 'Coffee' ].
	self inWindow: [ settings pressImport ].
	self assert: finances movements size equals: 2.
	self deny: (finances hasAccountNamed: 'Old account').
	self
		assert: settings importMessageText
		equals: 'Imported 2 movements and 1 new account from MM(01-12-2026-120000).mmbak. Every movement was replaced.'.
	self deny: settings importMessageIsAnError
]

{ #category : 'tests' }
FSSettingsImportTest >> testSaysWhereToPutTheBackupWhenThereIsNone [

	| before |
	before := finances movements.
	self inWindow: [ settings pressImport ].
	self assert: finances movements equals: before.
	self assert: settings importMessageText equals: 'No Money Manager backup (.mmbak) in ' , application importFolder fullName
		, '. Make one in Money Manager (Backup) and copy it there.'.
	self assert: settings importMessageIsAnError
]

{ #category : 'tests' }
FSSettingsImportTest >> testSaysWhyTheBackupCannotBeImported [

	self writeBackup: 'MM.mmbak' with: [ :backup | backup addAccount: 'Euros' currency: 'BOB' ].
	self inWindow: [ settings pressImport ].
	self
		assert: settings importMessageText
		equals: 'The account Euros is in BOB in Money Manager, but in EUR here. Nothing was imported.'.
	self assert: settings importMessageIsAnError
]

{ #category : 'tests' }
FSSettingsImportTest >> testTheDemoCannotImport [

	| demo |
	demo := FSSettingsPage on: finances in: FSToploDemoApplication new.
	[
		self deny: demo canImport.
		self assert: settings canImport ] ensure: [ demo stopListening ]
]

{ #category : 'helpers' }
FSSettingsImportTest >> writeBackup: aName with: aBlock [
	"Write a Money Manager backup in the import folder; aBlock fills it"

	| fixture |
	application importFolder ensureCreateDirectory.
	fixture := FSMoneyManagerBackupFixture inFile: application importFolder / aName.
	[ aBlock value: fixture ] ensure: [ fixture close ]
]
