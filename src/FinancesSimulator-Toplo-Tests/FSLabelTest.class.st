Class {
	#name : 'FSLabelTest',
	#superclass : 'TestCase',
	#category : 'FinancesSimulator-Toplo-Tests',
	#package : 'FinancesSimulator-Toplo-Tests'
}

{ #category : 'tests' }
FSLabelTest >> testCaptionsAndDetailsUseTheAppSecondaryText [

	self assert: (FSLabel caption: 'Net worth') colorToken equals: #'fs-color-text-secondary'.
	self assert: (FSLabel detail: '≈ 22,163 USD') colorToken equals: #'fs-color-text-secondary'
]
