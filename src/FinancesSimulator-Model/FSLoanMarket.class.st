"
I am what the Bolivian market offered for a home loan on one date: the official dollar rate and the UFV, the social housing rules, the banks' offers, the TRE paths to simulate and the property insurance rate. Every number comes with its source; see docs/LOANS.md.
"
Class {
	#name : 'FSLoanMarket',
	#superclass : 'Object',
	#instVars : [
		'exchangeRate',
		'ufv',
		'referenceSource',
		'propertyInsuranceRate',
		'propertyInsuranceSource',
		'rules',
		'offers',
		'trePaths',
		'treSource',
		'treCeiling',
		'treCeilingSource'
	],
	#category : 'FinancesSimulator-Model-Loans',
	#package : 'FinancesSimulator-Model',
	#tag : 'Loans'
}

{ #category : 'instance creation' }
FSLoanMarket class >> december2026 [
	"The market as researched on 2 December 2026; see docs/LOANS.md"

	^ self new setDecember2026
]

{ #category : 'accessing' }
FSLoanMarket >> exchangeRate [
	"The official dollar rate (TCO), in bolivianos"

	^ exchangeRate
]

{ #category : 'accessing' }
FSLoanMarket >> offers [

	^ offers
]

{ #category : 'accessing' }
FSLoanMarket >> propertyInsuranceRate [
	"Per year, on the appraised value"

	^ propertyInsuranceRate
]

{ #category : 'accessing' }
FSLoanMarket >> propertyInsuranceSource [

	^ propertyInsuranceSource
]

{ #category : 'accessing' }
FSLoanMarket >> referenceSource [
	"Where the dollar rate and the UFV come from"

	^ referenceSource
]

{ #category : 'accessing' }
FSLoanMarket >> rules [

	^ rules
]

{ #category : 'initialization' }
FSLoanMarket >> setDecember2026 [

	| checked bisa bcp union ganadero tre |
	checked := Date year: 2026 month: 12 day: 2.
	bisa := FSSource url: 'https://sjoven.bisa.com/assets/upload/files/TARIFARIO%20ACTUALIZADO.pdf' checkedOn: checked.
	bcp := FSSource url: 'https://www.bcp.com.bo/Tarifario/Tasas_Activas_Tarifario' checkedOn: checked.
	union := FSSource url: 'https://www.bancounion.com.bo/Unicasa' checkedOn: checked.
	ganadero := FSSource url: 'https://prodbgwebportal.blob.core.windows.net/assets/pdf-tarifario.pdf' checkedOn: checked.
	exchangeRate := 11.96s2.
	ufv := 3.38555s5.
	referenceSource := FSSource url: 'https://www.bcb.gob.bo' checkedOn: checked.
	treSource := FSSource
		             url: 'https://www.bcb.gob.bo/webdocs/tasas_interes/otras_tasas/NUEVA%20TRE%20GESTION-2026.pdf'
		             checkedOn: checked.
	treCeiling := 8 / 100.
	treCeilingSource := FSSource
		                    url:
		                    'https://www.bcb.gob.bo/webdocs/tasas_interes/PUBLICACION%202026%2011%2016%20TASAS%20ACT%20Y%20PAS.xlsx'
		                    checkedOn: checked.
	propertyInsuranceRate := 235 / 100000.
	propertyInsuranceSource := bcp.
	rules := FSSocialHousingRules new.
	tre := 383 / 10000.
	trePaths := {
		            (FSTrePath
			             named: 'TRE stays at 3.83 %'
			             startingAt: tre
			             risingEveryYear: 0
			             upTo: tre).
		            (FSTrePath
			             named: 'TRE rises 0.5 points a year, up to 8 %'
			             startingAt: tre
			             risingEveryYear: 5 / 1000
			             upTo: treCeiling).
		            (FSTrePath
			             named: 'TRE rises 1 point a year, up to 8 %'
			             startingAt: tre
			             risingEveryYear: 1 / 100
			             upTo: treCeiling) }.
	offers := {
		          (FSSocialHousingOffer
			           bank: 'BISA'
			           longestTerm: 10
			           desgravamen: 12 / 1000
			           source: bisa).
		          (FSSocialHousingOffer
			           bank: 'BCP'
			           longestTerm: 25
			           desgravamen: 115 / 10000
			           source: bcp).
		          (FSSocialHousingOffer
			           bank: 'Banco Unión'
			           longestTerm: 5
			           desgravamen: 96 / 10000
			           source: union).
		          ((FSCommercialOffer
			            bank: 'BISA'
			            longestTerm: 25
			            desgravamen: 12 / 1000
			            source: bisa) firstRate: 1225 / 10000 forMonths: 12 thenTrePlus: 1225 / 10000).
		          ((FSCommercialOffer
			            bank: 'BCP'
			            longestTerm: 25
			            desgravamen: 115 / 10000
			            source: bcp) firstRate: 1150 / 10000 forMonths: 12 thenTrePlus: 1000 / 10000).
		          ((FSCommercialOffer
			            bank: 'Banco Ganadero'
			            longestTerm: 30
			            desgravamen: 11952 / 1000000
			            source: ganadero) firstRate: 1225 / 10000 forMonths: 12 thenTrePlus: 1225 / 10000).
		          ((FSCommercialOffer
			            bank: 'Banco Unión'
			            longestTerm: 25
			            desgravamen: 96 / 10000
			            source: union) firstRate: 850 / 10000 forMonths: 12 thenTrePlus: 850 / 10000) }
]

{ #category : 'accessing' }
FSLoanMarket >> treCeiling [
	"The highest the TRE paths go: the low end of what new term deposits pay. The TRE is an average of what banks pay on all their deposits, savings accounts at about 2 % included, so it should stay below that"

	^ treCeiling
]

{ #category : 'accessing' }
FSLoanMarket >> treCeilingSource [

	^ treCeilingSource
]

{ #category : 'accessing' }
FSLoanMarket >> trePaths [

	^ trePaths
]

{ #category : 'accessing' }
FSLoanMarket >> treSource [

	^ treSource
]

{ #category : 'accessing' }
FSLoanMarket >> ufv [
	"The value of one UFV, in bolivianos"

	^ ufv
]
