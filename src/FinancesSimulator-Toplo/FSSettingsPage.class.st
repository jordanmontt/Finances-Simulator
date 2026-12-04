"
I am the Settings page: the accounts with their opening balance and today's balance, the exchange rates typed by hand, where the data is saved, the import from a Money Manager backup and the export to CSV. I keep the application, which knows where the data is saved.
"
Class {
	#name : 'FSSettingsPage',
	#superclass : 'FSPage',
	#instVars : [
		'application',
		'accounts',
		'accountsList',
		'accountNameInput',
		'accountCurrencySelect',
		'openingBalanceInput',
		'addAccountButton',
		'removeAccountButton',
		'accountMessage',
		'rates',
		'ratesList',
		'rateDateInput',
		'rateCurrencySelect',
		'rateValueInput',
		'addRateButton',
		'removeRateButton',
		'rateMessage',
		'folderLabel',
		'exportButton',
		'exportMessage',
		'importButton',
		'importMessage',
		'ratesStatusLabel'
	],
	#category : 'FinancesSimulator-Toplo-Pages',
	#package : 'FinancesSimulator-Toplo',
	#tag : 'Pages'
}

{ #category : 'instance creation' }
FSSettingsPage class >> on: aFinances in: anApplication [

	^ self new setApplication: anApplication finances: aFinances
]

{ #category : 'accessing' }
FSSettingsPage class >> title [

	^ 'Settings'
]

{ #category : 'rows' }
FSSettingsPage >> accountCellsOf: anAccount [

	^ {
		  anAccount name.
		  anAccount openingBalance printString.
		  (finances balanceOf: anAccount) printString }
]

{ #category : 'accounts' }
FSSettingsPage >> accountInputs [

	^ {
		  accountNameInput.
		  openingBalanceInput }
]

{ #category : 'accessing' }
FSSettingsPage >> accountMessageIsAnError [

	^ accountMessage colorToken = #'fs-color-loss'
]

{ #category : 'accessing' }
FSSettingsPage >> accountMessageText [

	^ accountMessage string
]

{ #category : 'rows' }
FSSettingsPage >> accountRowOf: someLabels [

	^ self tableRowOf: {
		  (self cellOf: someLabels first width: 130 alignedRight: false).
		  (self cellOf: someLabels second width: 130 alignedRight: true).
		  (self cellOf: someLabels third width: 130 alignedRight: true) }
]

{ #category : 'accessing' }
FSSettingsPage >> accountRows [

	^ accounts
]

{ #category : 'accessing' }
FSSettingsPage >> accountTexts [

	^ self accountInputs collect: [ :each | each text asString ]
]

{ #category : 'accounts' }
FSSettingsPage >> addAccount [
	"Add the account typed in the form, or say why it cannot be added"

	| name openingBalance |
	name := accountNameInput text asString trimBoth.
	[
		name ifEmpty: [ FSInvalidInput signal: 'Give the account a name' ].
		(finances hasAccountNamed: name) ifTrue: [ FSInvalidInput signal: 'There is already an account named ' , name ].
		openingBalance := FSMoney
			                  amount: (FSInputParser new decimalFrom: openingBalanceInput text asString)
			                  currency: (self currencyOf: accountCurrencySelect) ]
		on: FSInvalidInput
		do: [ :error | ^ self say: error messageText on: accountMessage isError: true ].
	self accountInputs do: [ :each | each text: '' ].
	finances addAccount: (FSAccount named: name openingBalance: openingBalance).
	self say: 'Account ' , name , ' added.' on: accountMessage isError: false
]

{ #category : 'rates' }
FSSettingsPage >> addRate [
	"Add the rate typed in the form, or say which value cannot be read"

	| parser rate |
	parser := FSInputParser new.
	rate := [
		        | value |
		        value := parser decimalFrom: rateValueInput text asString.
		        value > 0 ifFalse: [ FSInvalidInput signal: 'A rate must be more than zero' ].
		        FSRate
			        on: (parser dateFrom: rateDateInput text asString)
			        from: (self currencyOf: rateCurrencySelect)
			        to: FSCurrency bob
			        value: value ]
		        on: FSInvalidInput
		        do: [ :error | ^ self say: error messageText on: rateMessage isError: true ].
	{
		rateDateInput.
		rateValueInput } do: [ :each | each text: '' ].
	finances addRate: rate.
	self say: 'Rate of ' , (self dayNameOf: rate date) , ' added.' on: rateMessage isError: false
]

{ #category : 'accessing' }
FSSettingsPage >> canExport [

	^ exportButton isEnabled
]

{ #category : 'accessing' }
FSSettingsPage >> canImport [

	^ importButton isEnabled
]

{ #category : 'accessing' }
FSSettingsPage >> canRemoveAccount [

	^ removeAccountButton isEnabled
]

{ #category : 'accessing' }
FSSettingsPage >> canRemoveRate [

	^ removeRateButton isEnabled
]

{ #category : 'data' }
FSSettingsPage >> exportCsv [

	| folder |
	folder := application exportFolder.
	(FSCsvExporter on: finances) exportTo: folder.
	self say: 'Exported to ' , folder fullName on: exportMessage isError: false
]

{ #category : 'accessing' }
FSSettingsPage >> exportMessageIsAnError [

	^ exportMessage colorToken = #'fs-color-loss'
]

{ #category : 'accessing' }
FSSettingsPage >> exportMessageText [

	^ exportMessage string
]

{ #category : 'accessing' }
FSSettingsPage >> folderText [

	^ folderLabel string
]

{ #category : 'initialization' }
FSSettingsPage >> headerTitled: aTitle explained: anExplanation with: aButton [
	"What a table shows, and on the right the button that removes its chosen row"

	^ ToElement new
		  layout: BlLinearLayout horizontal alignCenterLeft;
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: {
			  (ToElement new
				   layout: (BlLinearLayout vertical interspace: 2);
				   constraintsDo: [ :c |
					   c horizontal matchParent.
					   c vertical fitContent ];
				   addChildren: {
					   (FSLabel heading: aTitle).
					   ((FSLabel detail: anExplanation)
						    beWrapped;
						    yourself) };
				   yourself).
			  aButton };
		  yourself
]

{ #category : 'data' }
FSSettingsPage >> importBackup [
	"Replace every movement with those of the newest Money Manager backup, or say why it cannot be done"

	| file accountCount |
	accountCount := finances accounts size.
	file := [
		        | newest |
		        newest := application newestBackup.
		        finances importBackup: (FSMoneyManagerBackup readFile: newest).
		        newest ]
		        on: FSInvalidInput
		        do: [ :error | ^ self say: error messageText on: importMessage isError: true ].
	self
		say: 'Imported ' , (self count: finances movements size of: 'movement') , ' and '
			, (self count: finances accounts size - accountCount of: 'new account') , ' from ' , file basename
			, '. Every movement was replaced.'
		on: importMessage
		isError: false
]

{ #category : 'accessing' }
FSSettingsPage >> importMessageIsAnError [

	^ importMessage colorToken = #'fs-color-loss'
]

{ #category : 'accessing' }
FSSettingsPage >> importMessageText [

	^ importMessage string
]

{ #category : 'initialization' }
FSSettingsPage >> initializeParts [

	accounts := #(  ).
	rates := #(  ).
	accountsList := self newListOf: [ :account | self newAccountRowOf: account ].
	accountNameInput := self newInputWithPlaceholder: 'As in Money Manager'.
	accountCurrencySelect := self newCurrencySelectOf: {
		                         FSCurrency bob.
		                         FSCurrency eur.
		                         FSCurrency usd }.
	openingBalanceInput := self newInputWithPlaceholder: '2.000,00'.
	addAccountButton := self newButton: 'Add account' doing: [ self addAccount ].
	addAccountButton addStamp: #primary.
	removeAccountButton := self newButton: 'Remove selected' doing: [ self removeSelectedAccount ].
	accountMessage := FSLabel detail: ''.
	ratesStatusLabel := FSLabel detail: application ratesDescription.
	ratesList := self newListOf: [ :rate | self newRateRowOf: rate ].
	rateDateInput := self newInputWithPlaceholder: '30/11/2026'.
	rateCurrencySelect := self newCurrencySelectOf: {
		                      FSCurrency usd.
		                      FSCurrency eur }.
	rateValueInput := self newInputWithPlaceholder: '6,96'.
	addRateButton := self newButton: 'Add rate' doing: [ self addRate ].
	addRateButton addStamp: #primary.
	removeRateButton := self newButton: 'Remove selected' doing: [ self removeSelectedRate ].
	rateMessage := FSLabel detail: ''.
	folderLabel := FSLabel body: application storageDescription.
	importButton := self newButton: 'Import from Money Manager' doing: [ self importBackup ].
	importButton enabled: application savesData.
	importMessage := FSLabel detail: ''.
	exportButton := self newButton: 'Export to CSV' doing: [ self exportCsv ].
	exportButton enabled: application savesData.
	exportMessage := FSLabel detail: ''.
	self addChildren: {
		(self fillingRowOf: {
			 self newAccountsCard.
			 self newRatesCard }).
		self newDataCard }
]

{ #category : 'accessing' }
FSSettingsPage >> listedAccountCount [

	^ accountsList dataAccessor size
]

{ #category : 'rows' }
FSSettingsPage >> newAccountRowOf: anAccount [

	^ self accountRowOf: ((self accountCellsOf: anAccount) collect: [ :each | FSLabel body: each ])
]

{ #category : 'initialization' }
FSSettingsPage >> newAccountsCard [

	^ (self cardWith: {
		   (self
			    headerTitled: 'Accounts'
			    explained: 'Named as in Money Manager, with what they held before the first movement. ' , self removeAccountHint
			    with: removeAccountButton).
		   (self accountRowOf: (#( 'Account' 'Opening balance' 'Balance today' ) collect: [ :each | FSLabel caption: each ])).
		   accountsList.
		   (FSLabel heading: 'Add an account').
		   (self formRowOf: {
			    (self field: 'Name' with: accountNameInput).
			    (self field: 'Currency' with: accountCurrencySelect).
			    (self field: 'Opening balance' with: openingBalanceInput).
			    addAccountButton }).
		   accountMessage })
		  constraintsDo: [ :c | c vertical matchParent ];
		  yourself
]

{ #category : 'initialization' }
FSSettingsPage >> newButton: aString doing: aBlock [

	^ ToButton new
		  labelText: aString;
		  clickAction: aBlock;
		  yourself
]

{ #category : 'initialization' }
FSSettingsPage >> newDataCard [

	^ self cardWith: {
		  (FSLabel heading: 'Your data').
		  (ToElement new
			   layout: (BlLinearLayout horizontal interspace: 16) alignCenterLeft;
			   constraintsDo: [ :c |
				   c horizontal matchParent.
				   c vertical fitContent ];
			   addChildren: {
				   (folderLabel
					    constraintsDo: [ :c | c horizontal matchParent ];
					    yourself).
				   importButton.
				   exportButton };
			   yourself).
		  (FSLabel detail:
			   'Import from Money Manager reads the newest backup (.mmbak) in the import folder, beside your data, and replaces every movement with its own. Accounts it does not know are added, at a zero opening balance.')
			  beWrapped.
		  importMessage.
		  (FSLabel detail:
			   'Export to CSV writes every account, movement, invoice, rate and planned payment to the export folder, beside your data.')
			  beWrapped.
		  exportMessage }
]

{ #category : 'initialization' }
FSSettingsPage >> newListOf: aRowBlock [
	"A list whose selection decides what Remove selected removes"

	| list |
	list := ToListElement new
		        useScrollbar: true;
		        nodeBuilder: [ :node :item :holder | node addChild: (aRowBlock value: item) ];
		        yourself.
	list addEventHandlerOn: ToListPrimarySelectionChangedEvent do: [ :event | self updateRemoveButtons ].
	^ list
]

{ #category : 'rows' }
FSSettingsPage >> newRateRowOf: aRate [

	^ self rateRowOf: ((self rateCellsOf: aRate) collect: [ :each | FSLabel body: each ])
]

{ #category : 'initialization' }
FSSettingsPage >> newRatesCard [

	^ (self cardWith: {
		   (self
			    headerTitled: 'Exchange rates'
			    explained:
				    'Bolivianos for one dollar or euro, typed by hand: what you got. The official rates on the bank''s invoices are used too: they are on the Exchange page. The BCB''s rates are downloaded every time the app opens; on a day you typed a rate, yours wins.'
			    with: removeRateButton).
		   ratesStatusLabel.
		   (self rateRowOf: (#( 'Date' 'Rate' ) collect: [ :each | FSLabel caption: each ])).
		   ratesList.
		   (FSLabel heading: 'Add a rate').
		   (self formRowOf: {
			    (self field: 'Date' with: rateDateInput).
			    (self field: 'Currency' with: rateCurrencySelect).
			    (self field: 'BOB for one unit' with: rateValueInput).
			    addRateButton }).
		   rateMessage })
		  constraintsDo: [ :c | c vertical matchParent ];
		  yourself
]

{ #category : 'simulating' }
FSSettingsPage >> pressAddAccount [

	self press: addAccountButton
]

{ #category : 'simulating' }
FSSettingsPage >> pressAddRate [

	self press: addRateButton
]

{ #category : 'simulating' }
FSSettingsPage >> pressExport [

	self press: exportButton
]

{ #category : 'simulating' }
FSSettingsPage >> pressImport [

	self press: importButton
]

{ #category : 'simulating' }
FSSettingsPage >> pressRemoveAccount [

	self press: removeAccountButton
]

{ #category : 'simulating' }
FSSettingsPage >> pressRemoveRate [

	self press: removeRateButton
]

{ #category : 'rows' }
FSSettingsPage >> rateCellsOf: aRate [

	^ {
		  (self dayNameOf: aRate date).
		  (String streamContents: [ :stream |
			   stream << '1 ' << aRate from printString << ' = ' << (FSRate stringOf: aRate value) << ' ' << aRate to printString ]) }
]

{ #category : 'accessing' }
FSSettingsPage >> rateMessageIsAnError [

	^ rateMessage colorToken = #'fs-color-loss'
]

{ #category : 'accessing' }
FSSettingsPage >> rateMessageText [

	^ rateMessage string
]

{ #category : 'rows' }
FSSettingsPage >> rateRowOf: someLabels [

	^ self tableRowOf: {
		  (self cellOf: someLabels first width: 110 alignedRight: false).
		  someLabels second }
]

{ #category : 'accessing' }
FSSettingsPage >> rateRows [

	^ rates
]

{ #category : 'accessing' }
FSSettingsPage >> ratesStatus [

	^ ratesStatusLabel string
]

{ #category : 'updating' }
FSSettingsPage >> refresh [
	"The rows are new, so nothing stays chosen. The lists apply that later (they announce it with ToListPrimarySelectionChangedEvent), so until then their selection still counts the old rows: the buttons are disabled here, not computed from it"

	accounts := finances accounts.
	accountsList dataAccessor removeAll.
	accountsList dataAccessor addAll: accounts.
	accountsList selecter deselectAll.
	rates := finances rates.
	ratesList dataAccessor removeAll.
	ratesList dataAccessor addAll: rates.
	ratesList selecter deselectAll.
	removeAccountButton enabled: false.
	removeRateButton enabled: false.
	ratesStatusLabel text: application ratesDescription
]

{ #category : 'texts' }
FSSettingsPage >> removeAccountHint [

	^ 'Only an account no movement uses can be removed.'
]

{ #category : 'accounts' }
FSSettingsPage >> removeSelectedAccount [

	finances removeAccount: (accounts at: accountsList selectionModel selectedIndexes first)
]

{ #category : 'rates' }
FSSettingsPage >> removeSelectedRate [

	finances removeRate: (rates at: ratesList selectionModel selectedIndexes first)
]

{ #category : 'simulating' }
FSSettingsPage >> selectAccountAt: anIndex [

	accountsList selecter selectOnlyIndex: anIndex
]

{ #category : 'simulating' }
FSSettingsPage >> selectAccountCurrencyNamed: aString [

	self selectCurrencyNamed: aString in: accountCurrencySelect
]

{ #category : 'simulating' }
FSSettingsPage >> selectRateAt: anIndex [

	ratesList selecter selectOnlyIndex: anIndex
]

{ #category : 'simulating' }
FSSettingsPage >> selectRateCurrencyNamed: aString [

	self selectCurrencyNamed: aString in: rateCurrencySelect
]

{ #category : 'initialization' }
FSSettingsPage >> setApplication: anApplication finances: aFinances [
	"The application first: the page says where it saves the data"

	application := anApplication.
	self setFinances: aFinances
]

{ #category : 'updating' }
FSSettingsPage >> stopListening [

	super stopListening.
	self stopFilterOf: accountCurrencySelect.
	self stopFilterOf: rateCurrencySelect
]

{ #category : 'rows' }
FSSettingsPage >> tableRowOf: someCells [

	^ ToElement new
		  layout: (BlLinearLayout horizontal interspace: 16) alignCenterLeft;
		  padding: (BlInsets
			   top: 4
			   left: 0
			   bottom: 4
			   right: 16);
		  constraintsDo: [ :c |
			  c horizontal matchParent.
			  c vertical fitContent ];
		  addChildren: someCells;
		  yourself
]

{ #category : 'simulating' }
FSSettingsPage >> typeAccountName: aName openingBalance: aBalance [

	accountNameInput text: aName.
	openingBalanceInput text: aBalance
]

{ #category : 'simulating' }
FSSettingsPage >> typeRateDate: aDate value: aValue [

	rateDateInput text: aDate.
	rateValueInput text: aValue
]

{ #category : 'updating' }
FSSettingsPage >> updateRemoveButtons [
	"An account a movement uses cannot be removed"

	| chosenAccounts |
	chosenAccounts := accountsList selectionModel selectedIndexes collect: [ :index | accounts at: index ].
	removeAccountButton enabled: (chosenAccounts isNotEmpty and: [ chosenAccounts noneSatisfy: [ :each | finances isInUse: each ] ]).
	removeRateButton enabled: ratesList selectionModel selectedIndexes isNotEmpty
]
