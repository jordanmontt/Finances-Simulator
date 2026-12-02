"
I am the Settings page: the accounts and their opening balances, the exchange rates entered by hand, where the data is saved, and the CSV export.

An account that movements use cannot be removed. The official rates printed on the bank's invoices are used too; they are listed on the Exchange page, not here.
"
Class {
	#name : 'FSSettingsPresenter',
	#superclass : 'FSPresenter',
	#instVars : [
		'accountsTable',
		'accountNameInput',
		'accountCurrencyList',
		'openingBalanceInput',
		'addAccountButton',
		'removeAccountButton',
		'ratesTable',
		'rateDateInput',
		'rateCurrencyList',
		'rateValueInput',
		'addRateButton',
		'removeRateButton',
		'folderLabel',
		'exportButton',
		'messageLabel'
	],
	#category : 'FinancesSimulator-UI-Presenters',
	#package : 'FinancesSimulator-UI',
	#tag : 'Presenters'
}

{ #category : 'accessing' }
FSSettingsPresenter >> accountCellsOf: anAccount [

	^ {
		  anAccount name.
		  anAccount openingBalance printString.
		  (finances balanceOf: anAccount) printString }
]

{ #category : 'accessing' }
FSSettingsPresenter >> accountRows [

	^ accountsTable items
]

{ #category : 'actions' }
FSSettingsPresenter >> addAccount [
	"Add the account typed in the form, or say why it cannot be added"

	| name openingBalance |
	name := accountNameInput text asString trimBoth.
	[
		name ifEmpty: [ FSInvalidInput signal: 'Give the account a name' ].
		(finances hasAccountNamed: name) ifTrue: [ FSInvalidInput signal: 'There is already an account named ' , name ].
		openingBalance := FSMoney
			                  amount: (FSInputParser new decimalFrom: openingBalanceInput text)
			                  currency: accountCurrencyList selectedItem ]
		on: FSInvalidInput
		do: [ :error | ^ messageLabel label: error messageText ].
	messageLabel label: ''.
	accountNameInput text: ''.
	openingBalanceInput text: ''.
	finances addAccount: (FSAccount named: name openingBalance: openingBalance)
]

{ #category : 'actions' }
FSSettingsPresenter >> addRate [
	"Add the rate typed in the form, or say which value cannot be read"

	| parser rate |
	parser := FSInputParser new.
	rate := [
		        | value |
		        value := parser decimalFrom: rateValueInput text.
		        value > 0 ifFalse: [ FSInvalidInput signal: 'A rate must be more than zero' ].
		        FSRate
			        on: (parser dateFrom: rateDateInput text)
			        from: rateCurrencyList selectedItem
			        to: FSCurrency bob
			        value: value ]
		        on: FSInvalidInput
		        do: [ :error | ^ messageLabel label: error messageText ].
	messageLabel label: ''.
	rateDateInput text: ''.
	rateValueInput text: ''.
	finances addRate: rate
]

{ #category : 'testing' }
FSSettingsPresenter >> canExport [

	^ exportButton isEnabled
]

{ #category : 'testing' }
FSSettingsPresenter >> canRemoveAccount [

	^ removeAccountButton isEnabled
]

{ #category : 'testing' }
FSSettingsPresenter >> canRemoveRate [

	^ removeRateButton isEnabled
]

{ #category : 'initialization' }
FSSettingsPresenter >> connectPresenters [

	accountsTable whenSelectionChangedDo: [ self updateRemoveButtons ].
	ratesTable whenSelectionChangedDo: [ self updateRemoveButtons ].
	super connectPresenters
]

{ #category : 'layout' }
FSSettingsPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 16;
		  spacing: 12;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 32;
			   add: (SpBoxLayout newTopToBottom
				    spacing: 8;
				    add: (self
					     section: 'Accounts'
					     explained: 'Named as in Money Manager, with what they held before the first movement'
					     with: accountsTable);
				    add: (SpBoxLayout newLeftToRight
					     spacing: 4;
					     add: accountNameInput;
					     add: accountCurrencyList width: 70;
					     add: openingBalanceInput;
					     yourself)
				    expand: false;
				    add: (SpBoxLayout newLeftToRight
					     spacing: 8;
					     add: addAccountButton expand: false;
					     add: removeAccountButton expand: false;
					     yourself)
				    expand: false;
				    yourself);
			   add: (SpBoxLayout newTopToBottom
				    spacing: 8;
				    add: (self
					     section: 'Exchange rates'
					     explained: 'BOB for one unit. The official rates on the bank invoices are used too'
					     with: ratesTable);
				    add: (SpBoxLayout newLeftToRight
					     spacing: 4;
					     add: rateDateInput;
					     add: rateCurrencyList width: 70;
					     add: rateValueInput;
					     yourself)
				    expand: false;
				    add: (SpBoxLayout newLeftToRight
					     spacing: 8;
					     add: addRateButton expand: false;
					     add: removeRateButton expand: false;
					     yourself)
				    expand: false;
				    yourself);
			   yourself);
		  add: (SpBoxLayout newLeftToRight
			   spacing: 8;
			   vAlignCenter;
			   add: folderLabel;
			   add: exportButton expand: false;
			   yourself)
		  expand: false;
		  add: messageLabel expand: false;
		  yourself
]

{ #category : 'actions' }
FSSettingsPresenter >> exportCsv [

	| folder |
	folder := self application exportFolder.
	(FSCsvExporter on: finances) exportTo: folder.
	messageLabel label: 'Exported to ' , folder fullName
]

{ #category : 'accessing' }
FSSettingsPresenter >> folderText [

	^ folderLabel label
]

{ #category : 'initialization' }
FSSettingsPresenter >> initializePresenters [

	accountsTable := self newTable.
	accountsTable
		addColumn: (self column: 'Account' width: 140 evaluated: [ :each | (self accountCellsOf: each) at: 1 ]);
		addColumn: (self numberColumn: 'Opening balance' width: 140 evaluated: [ :each | (self accountCellsOf: each) at: 2 ]);
		addColumn: (self numberColumn: 'Balance today' width: 140 evaluated: [ :each | (self accountCellsOf: each) at: 3 ]);
		addColumn: self fillerColumn.
	accountNameInput := self newTextInput
		                    placeholder: 'Name, as in Money Manager';
		                    yourself.
	accountCurrencyList := self newCurrencyListOf: {
		                       FSCurrency bob.
		                       FSCurrency eur.
		                       FSCurrency usd }.
	openingBalanceInput := self newTextInput
		                       placeholder: 'Opening balance';
		                       yourself.
	addAccountButton := self newButton
		                    label: 'Add account';
		                    action: [ self addAccount ];
		                    yourself.
	removeAccountButton := self newButton
		                       label: 'Remove selected';
		                       help: 'Remove the selected account. Only an account no movement uses can be removed';
		                       action: [ self removeSelectedAccount ];
		                       yourself.
	ratesTable := self newTable.
	ratesTable
		addColumn: (self column: 'Date' width: 110 evaluated: [ :each | (self rateCellsOf: each) at: 1 ]);
		addColumn: (self column: 'Rate' evaluated: [ :each | (self rateCellsOf: each) at: 2 ]).
	rateDateInput := self newTextInput
		                 placeholder: 'Date, 30/11/2026';
		                 yourself.
	rateCurrencyList := self newCurrencyListOf: {
		                    FSCurrency usd.
		                    FSCurrency eur }.
	rateValueInput := self newTextInput
		                  placeholder: 'BOB for one unit';
		                  yourself.
	addRateButton := self newButton
		                 label: 'Add rate';
		                 action: [ self addRate ];
		                 yourself.
	removeRateButton := self newButton
		                    label: 'Remove selected';
		                    help: 'Remove the selected rate';
		                    action: [ self removeSelectedRate ];
		                    yourself.
	folderLabel := self detailLabel: ''.
	exportButton := self newButton
		                label: 'Export to CSV';
		                help: 'Write every account, movement, invoice, rate and planned payment to CSV files';
		                action: [ self exportCsv ];
		                yourself.
	messageLabel := self newLabel
		                addStyle: 'fsError';
		                yourself
]

{ #category : 'accessing' }
FSSettingsPresenter >> messageText [

	^ messageLabel label
]

{ #category : 'initialization' }
FSSettingsPresenter >> newCurrencyListOf: someCurrencies [

	^ self newDropList
		  display: [ :each | each printString ];
		  items: someCurrencies;
		  yourself
]

{ #category : 'simulating' }
FSSettingsPresenter >> pressAddAccount [

	addAccountButton click
]

{ #category : 'simulating' }
FSSettingsPresenter >> pressAddRate [

	addRateButton click
]

{ #category : 'simulating' }
FSSettingsPresenter >> pressExport [

	exportButton click
]

{ #category : 'simulating' }
FSSettingsPresenter >> pressRemoveAccount [

	removeAccountButton click
]

{ #category : 'simulating' }
FSSettingsPresenter >> pressRemoveRate [

	removeRateButton click
]

{ #category : 'accessing' }
FSSettingsPresenter >> rateCellsOf: aRate [

	^ {
		  (self dayNameOf: aRate date).
		  (String streamContents: [ :stream |
			   stream << '1 ' << aRate from printString << ' = ' << (FSRate stringOf: aRate value) << ' ' << aRate to printString ]) }
]

{ #category : 'accessing' }
FSSettingsPresenter >> rateRows [

	^ ratesTable items
]

{ #category : 'updating' }
FSSettingsPresenter >> refresh [

	accountsTable items: finances accounts.
	ratesTable items: finances rates.
	folderLabel label: self application storageDescription.
	exportButton enabled: self application savesData.
	self updateRemoveButtons
]

{ #category : 'actions' }
FSSettingsPresenter >> removeSelectedAccount [

	finances removeAccount: accountsTable selectedItem
]

{ #category : 'actions' }
FSSettingsPresenter >> removeSelectedRate [

	finances removeRate: ratesTable selectedItem
]

{ #category : 'simulating' }
FSSettingsPresenter >> selectAccountAt: anIndex [

	accountsTable selectIndex: anIndex
]

{ #category : 'simulating' }
FSSettingsPresenter >> selectAccountCurrencyNamed: aString [

	accountCurrencyList selectItem: (FSCurrency fromCode: aString)
]

{ #category : 'simulating' }
FSSettingsPresenter >> selectRateAt: anIndex [

	ratesTable selectIndex: anIndex
]

{ #category : 'simulating' }
FSSettingsPresenter >> typeAccountName: aName openingBalance: aBalance [

	accountNameInput text: aName.
	openingBalanceInput text: aBalance
]

{ #category : 'simulating' }
FSSettingsPresenter >> typeRateDate: aDate value: aValue [

	rateDateInput text: aDate.
	rateValueInput text: aValue
]

{ #category : 'updating' }
FSSettingsPresenter >> updateRemoveButtons [

	removeAccountButton enabled:
		(accountsTable selectedItem ifNil: [ false ] ifNotNil: [ :account | (finances isInUse: account) not ]).
	removeRateButton enabled: ratesTable selectedItem isNotNil
]
