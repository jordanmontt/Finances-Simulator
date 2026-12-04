"
I download the BCB's daily rates, as the GitHub Action of this repository keeps them on its rates branch (see docs/CURRENCIES.md). Tests use a subclass that answers without the network.
"
Class {
	#name : 'FSBcbRatesDownload',
	#superclass : 'Object',
	#category : 'FinancesSimulator-Model-Exchange',
	#package : 'FinancesSimulator-Model',
	#tag : 'Exchange'
}

{ #category : 'downloading' }
FSBcbRatesDownload >> contents [
	"The file as text; a NetworkError or ZnHttpUnsuccessful when it cannot be had"

	^ ZnClient new
		  timeout: 15;
		  enforceHttpSuccess: true;
		  get: self url
]

{ #category : 'downloading' }
FSBcbRatesDownload >> url [

	^ 'https://raw.githubusercontent.com/jordanmontt/Finances-Simulator/rates/bcb-rates.csv'
]
