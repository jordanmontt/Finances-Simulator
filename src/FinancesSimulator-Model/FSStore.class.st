"
I keep FSFinances in a STON file, data.ston, inside my folder, which lives outside the repository because it holds the user's private data.

When I follow an FSFinances, I save it after every change it announces.
"
Class {
	#name : 'FSStore',
	#superclass : 'Object',
	#instVars : [
		'folder'
	],
	#category : 'FinancesSimulator-Model-Persistence',
	#package : 'FinancesSimulator-Model',
	#tag : 'Persistence'
}

{ #category : 'instance creation' }
FSStore class >> inFolder: aFileReference [

	^ self new setFolder: aFileReference
]

{ #category : 'accessing' }
FSStore >> dataFile [

	^ folder / 'data.ston'
]

{ #category : 'accessing' }
FSStore >> folder [

	^ folder
]

{ #category : 'saving' }
FSStore >> follow: aFinances [

	aFinances whenChangedDo: [ self save: aFinances ] for: self
]

{ #category : 'loading' }
FSStore >> load [
	"Answer the saved finances, or new empty ones when nothing was saved yet"

	self dataFile exists ifFalse: [ ^ FSFinances new ].
	^ self dataFile readStreamDo: [ :stream | STON fromStream: stream ]
]

{ #category : 'saving' }
FSStore >> save: aFinances [
	"Write to a temporary file first and rename it, so a failed save never leaves a half-written data file"

	| temporary |
	folder ensureCreateDirectory.
	temporary := folder / 'data.ston.tmp'.
	temporary ensureDelete.
	temporary writeStreamDo: [ :stream | STON put: aFinances onStreamPretty: stream ].
	self dataFile ensureDelete.
	temporary renameTo: self dataFile basename
]

{ #category : 'initialization' }
FSStore >> setFolder: aFileReference [

	folder := aFileReference
]

{ #category : 'saving' }
FSStore >> stopFollowing: aFinances [

	aFinances unsubscribe: self
]
