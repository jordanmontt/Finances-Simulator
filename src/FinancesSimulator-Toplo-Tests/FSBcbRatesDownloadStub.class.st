"
I answer the BCB's rates without the network: what my block answers, or the error it signals.
"
Class {
	#name : 'FSBcbRatesDownloadStub',
	#superclass : 'FSBcbRatesDownload',
	#instVars : [
		'answer'
	],
	#category : 'FinancesSimulator-Toplo-Tests-Support',
	#package : 'FinancesSimulator-Toplo-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
FSBcbRatesDownloadStub class >> answering: aBlock [

	^ self new setAnswer: aBlock
]

{ #category : 'instance creation' }
FSBcbRatesDownloadStub class >> offline [

	^ self answering: [ ConnectionTimedOut signal: 'No connection' ]
]

{ #category : 'downloading' }
FSBcbRatesDownloadStub >> contents [

	^ answer value
]

{ #category : 'initialization' }
FSBcbRatesDownloadStub >> setAnswer: aBlock [

	answer := aBlock
]
