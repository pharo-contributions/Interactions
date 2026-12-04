"
I display the progress of a job and, below it, the progress of the jobs run during it.
I am closed when the job ends: I have no button when opened as a dialog.
"
Class {
	#name : 'ITProgressPanelPresenter',
	#superclass : 'SpPresenter',
	#category : 'Interactions-Widgets',
	#package : 'Interactions-Widgets'
}

{ #category : 'specs' }
ITProgressPanelPresenter class >> defaultPreferredExtent [

	^ self extentForJobs: 1
]

{ #category : 'specs' }
ITProgressPanelPresenter class >> extentForJobs: aNumber [

	^ self jobExtent x @ ((self jobExtent y * aNumber) + self windowDecorationHeight)
]

{ #category : 'specs' }
ITProgressPanelPresenter class >> jobExtent [

	^ SpJobPresenter defaultPreferredExtent
]

{ #category : 'specs' }
ITProgressPanelPresenter class >> windowDecorationHeight [
	"The job extent is the one of a window without decorations: keep room for the title bar and the borders"

	^ 40
]

{ #category : 'adding' }
ITProgressPanelPresenter >> addJob: aJob [

	| presenter |
	presenter := ITJobPresenter newApplication: self application model: aJob.
	self layout add: presenter expand: false.
	self resizeWindow.
	^ presenter
]

{ #category : 'layout' }
ITProgressPanelPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
]

{ #category : 'initialization' }
ITProgressPanelPresenter >> initializeDialogWindow: aDialogWindowPresenter [
]

{ #category : 'initialization' }
ITProgressPanelPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter centered
]

{ #category : 'accessing' }
ITProgressPanelPresenter >> jobPresenters [

	^ self layout children
]

{ #category : 'removing' }
ITProgressPanelPresenter >> removeJobPresenter: aPresenter [

	self layout remove: aPresenter.
	self resizeWindow
]

{ #category : 'updating' }
ITProgressPanelPresenter >> resizeWindow [

	self withWindowDo: [ :window |
		window resize: (self class extentForJobs: (self jobPresenters size max: 1)) ]
]
