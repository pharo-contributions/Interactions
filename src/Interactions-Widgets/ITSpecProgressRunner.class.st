"
I display the progress of an `ITProgress` in a Spec window.

The block runs in another process to keep the UI alive while the caller waits for its end.
Its result is answered to the caller and its errors are signaled again in the caller process.

A progress run while my window is open is displayed in it, below the running one.

```
ITProgressRunner default: (ITSpecProgressRunner application: anApplication)
```
"
Class {
	#name : 'ITSpecProgressRunner',
	#superclass : 'ITProgressRunner',
	#instVars : [
		'application',
		'panel'
	],
	#category : 'Interactions-Widgets',
	#package : 'Interactions-Widgets'
}

{ #category : 'instance creation' }
ITSpecProgressRunner class >> application: anApplication [

	^ self new
		application: anApplication;
		yourself
]

{ #category : 'accessing' }
ITSpecProgressRunner >> application [

	^ application
]

{ #category : 'accessing' }
ITSpecProgressRunner >> application: anApplication [

	application := anApplication
]

{ #category : 'private' }
ITSpecProgressRunner >> applicationFor: aProgress [

	^ aProgress application ifNil: [ application ]
]

{ #category : 'private' }
ITSpecProgressRunner >> inUIProcessOf: aPresenter do: aBlock [
	"The job process can interrupt the UI process at any time: only the UI process can change what is displayed"

	| done result |
	done := Semaphore new.
	aPresenter application defer: [ [ result := aBlock value ] ensure: [ done signal ] ].
	done wait.
	^ result
]

{ #category : 'testing' }
ITSpecProgressRunner >> isUIProcessActive [

	^ Processor activeProcess == UIManager default uiProcess
]

{ #category : 'private' }
ITSpecProgressRunner >> jobPriority [
	"Above the UI process. With the same priority, a job waiting often (e.g. for network data) only runs once per UI cycle: a download is many times slower as soon as the UI has something to draw"

	^ Processor userSchedulingPriority + 1
]

{ #category : 'private' }
ITSpecProgressRunner >> newJobFor: aProgress [

	^ SpJob newTitle: aProgress title block: aProgress block
]

{ #category : 'private' }
ITSpecProgressRunner >> newWindowOn: aPresenter [
	"Waiting for the end of the job blocks the caller: when it is the UI process, the window would not be drawn.
	 A modal window keeps the UI running while waiting"

	self isUIProcessActive ifFalse: [ ^ aPresenter asWindow ].
	^ aPresenter asModalWindow
		closeOnBackdropClick: false;
		yourself
]

{ #category : 'accessing' }
ITSpecProgressRunner >> panel [
	"The progress window I have open, if any: a progress run meanwhile is displayed in it"

	^ panel
]

{ #category : 'running' }
ITSpecProgressRunner >> run: aProgress [
	"A progress run while my window is open is displayed in it.
	 Not when it is run by the UI process: it would wait for itself to update the window"

	| openPanel |
	openPanel := panel.
	^ (openPanel isNil or: [ self isUIProcessActive ])
		ifTrue: [ self runInNewWindow: aProgress ]
		ifFalse: [ self run: aProgress in: openPanel ]
]

{ #category : 'running' }
ITSpecProgressRunner >> run: aProgress in: aPanel [
	"A progress run during another one is displayed in the same window, below it"

	| job presenter |
	job := self newJobFor: aProgress.
	presenter := self inUIProcessOf: aPanel do: [ self show: job in: aPanel ].
	^ [ job run ] ensure: [ self inUIProcessOf: aPanel do: [ aPanel removeJobPresenter: presenter ] ]
]

{ #category : 'running' }
ITSpecProgressRunner >> runInNewWindow: aProgress [

	| app newPanel previousPanel job window done isJobEnded result error |
	app := self applicationFor: aProgress.
	done := Semaphore new.
	isJobEnded := false.
	job := self newJobFor: aProgress.
	newPanel := ITProgressPanelPresenter newApplication: app.
	self show: job in: newPanel.
	window := self newWindowOn: newPanel.
	window
		title: aProgress title;
		owner: (aProgress parentWindow ifNil: [ app topWindow ]);
		whenOpenedDo: [
			newPanel resizeWindow.
			[ [ [ result := self runJob: job ]
				on: Error
				do: [ :anError | error := anError ] ]
				ensure: [
					isJobEnded := true.
					panel := previousPanel.
					self inUIProcessOf: newPanel do: [ window close ].
					done signal ] ] forkAt: self jobPriority ];
		whenClosedDo: [ "Closed by the user: do not block the caller"
			isJobEnded ifFalse: [ done signal ] ].
	previousPanel := panel.
	panel := newPanel.
	window open.
	done wait.
	error ifNotNil: [ error signal ].
	^ result
]

{ #category : 'private' }
ITSpecProgressRunner >> runJob: aJob [
	"The job runs in its own process: a progress run during it uses me"

	^ ITProgressRunner use: self during: [ aJob run ]
]

{ #category : 'private' }
ITSpecProgressRunner >> show: aJob in: aPanel [

	| presenter isUpdatePending requestTime lastUpdate update |
	presenter := aPanel addJob: aJob.
	isUpdatePending := false.
	update := [
		isUpdatePending := false.
		lastUpdate := Time millisecondClockValue.
		presenter updatePresenter ].
	aJob
		installOn: presenter announcer;
		whenChangedDo: [
			"A job may change very often (e.g. on each received chunk of a download) and is run by a process that can interrupt the UI process: the UI process displays the last state of the job, once per update period.
			 Each display of the window can block the whole VM until the next screen refresh"
			isUpdatePending
				ifFalse: [
					| wait |
					isUpdatePending := true.
					requestTime := Time millisecondClockValue.
					wait := lastUpdate ifNil: [ 0 ] ifNotNil: [ self updatePeriodInMs - (requestTime - lastUpdate) ].
					wait > 0
						ifTrue: [ [ (Delay forMilliseconds: wait) wait. aPanel application defer: update ] fork ]
						ifFalse: [ aPanel application defer: update ] ]
				ifTrue: [ "A job that never waits does not let the UI process run"
					Time millisecondClockValue - requestTime >= (2 * self updatePeriodInMs) ifTrue: [
						requestTime := Time millisecondClockValue.
						(Delay forMilliseconds: self uiTurnInMs) wait ] ] ].
	^ presenter
]

{ #category : 'private' }
ITSpecProgressRunner >> uiTurnInMs [
	"The time given to a starved UI process to display the progress"

	^ 10
]

{ #category : 'accessing' }
ITSpecProgressRunner >> updatePeriodInMs [
	"The time between two displays of the progress of a job"

	^ 200
]
