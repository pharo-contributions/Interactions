Class {
	#name : 'SpecInteractionTest',
	#superclass : 'TestCase',
	#instVars : [
		'backend',
		'widget'
	],
	#category : 'Interactions-Tests',
	#package : 'Interactions-Tests'
}

{ #category : 'running' }
SpecInteractionTest >> setUp [
	super setUp.

	backend := SpecInteraction default
]

{ #category : 'running' }
SpecInteractionTest >> tearDown [ 
	widget ifNotNil: [ :w | w delete ].
	super tearDown
]

{ #category : 'tests' }
SpecInteractionTest >> testCanOpenAConfirmation [

	| confirm window |
	confirm := ITConfirmation new
		title: 'Remove File';
		message: 'Are you sure you want to delete this file?';
		yesLabel: 'delete'.
		
	widget := backend widgetFor: confirm.
	widget doInteraction. 
	
	window := widget window.
	self assert: window title equals: confirm title.
	self assert: widget message equals: confirm message.
	self assertCollection: (window buttons collect: #label) hasSameElements: #('no' 'delete')
]

{ #category : 'tests' }
SpecInteractionTest >> testCanOpenARequest [

	| request window |
	request := ITRequest new
		title: 'Image name';
		message: 'Please enter a name:';
		initialAnswer: 'MyImage';
		validateAnswer: [ :text | text isNotNil and: [ text trimBoth isNotEmpty ] ];
		yourself.

	widget := backend widgetFor: request.
	widget doInteraction.

	window := widget window.
	self assert: window title equals: request title.
	self assert: widget message equals: request message.
	self assert: widget textInputPresenter text equals: request initialAnswer
]

{ #category : 'tests' }
SpecInteractionTest >> testCanOpenARequestWithoutMessage [

	| request |
	request := ITRequest new
		title: 'Image name';
		yourself.

	widget := backend widgetFor: request.
	widget doInteraction.

	self assert: widget window title equals: request title
]

{ #category : 'tests' }
SpecInteractionTest >> testCanOpenAUIChoice [

	| choice window |
	choice := ITUIChoice new
		title: 'Select a template';
		message: 'Which template do you want?';
		items: #( foo bar );
		displayBlock: [ :value | value asString ];
		yourself.

	widget := backend widgetFor: choice.
	widget doInteraction.

	window := widget window.
	self assert: window title equals: choice title.
	self assert: widget message equals: choice message
]

{ #category : 'tests' }
SpecInteractionTest >> testCanOpenAnInformation [

	| inform window |
	inform := ITInformation new
		title: 'Some confirmation needed';
		message: 'Do you want to proceed?'.
		
	widget := backend widgetFor: inform.
	widget doInteraction. 
	
	window := widget window.
	self assert: window title equals: inform title.
	self assert: widget message equals: inform message.
	self assertCollection: (window buttons collect: #label) hasSameElements: #('Ok')
]

{ #category : 'tests' }
SpecInteractionTest >> testCanOpenAFileRequest [

	| fileRequest folder dialog |
	folder := FileSystem memory root.
	fileRequest := ITFileRequest new
		title: 'Image file to open?';
		filter: '.image';
		currentFolder: folder;
		yourself.

	dialog := backend widgetFor: fileRequest.

	self assert: dialog isOpenFile.
	self assert: dialog title equals: fileRequest title.
	self assert: dialog filters equals: #( '.image' ).
	self assert: dialog path equals: folder
]

{ #category : 'tests' }
SpecInteractionTest >> testCanOpenAFolderRequest [

	| fileRequest folder dialog |
	folder := FileSystem memory root.
	fileRequest := ITFileRequest new
		beForFolderOpening;
		title: 'Folder to open?';
		currentFolder: folder;
		yourself.

	dialog := backend widgetFor: fileRequest.

	self assert: dialog isOpenDirectory.
	self assert: dialog title equals: fileRequest title.
	self assert: dialog path equals: folder
]

{ #category : 'helpers' }
SpecInteractionTest >> morphicFileDialogFor: aFileRequest [

	(Smalltalk hasClassNamed: #StOpenFilePresenter)
		ifFalse: [ self skip: 'Morphic file dialogs (NewTools) not loaded' ].
	^ SpMorphicBackend new newFileDialogFor: (backend widgetFor: aFileRequest)
]

{ #category : 'tests' }
SpecInteractionTest >> testCanSelectAFile [

	| fileRequest fs bImage dialog |
	fs := FileSystem memory.
	(fs root / 'a.image') ensureCreateFile.
	bImage := (fs root / 'b.image') ensureCreateFile.
	fileRequest := ITFileRequest new
		title: 'Image file to open?';
		filter: '.image';
		currentFolder: fs root;
		yourself.

	dialog := self morphicFileDialogFor: fileRequest.
	dialog selectFile: bImage.

	self assert: dialog fileNavigationSystem currentDirectory equals: fs root.
	self assert: dialog selectedEntry equals: bImage
]

{ #category : 'tests' }
SpecInteractionTest >> testCanSelectAFolder [

	| fileRequest fs bFolder dialog |
	fs := FileSystem memory.
	(fs root / 'a') ensureCreateDirectory.
	bFolder := (fs root / 'b') ensureCreateDirectory.
	fileRequest := ITFileRequest new
		beForFolderOpening;
		title: 'Folder to open?';
		currentFolder: fs root;
		yourself.

	dialog := self morphicFileDialogFor: fileRequest.
	dialog selectFile: bFolder.

	self assert: dialog fileNavigationSystem currentDirectory equals: fs root.
	self assert: dialog selectedEntry equals: bFolder
]
