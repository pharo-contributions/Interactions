"
I display the progress of an `ITProgress` in a Spec window.

The block runs in another process to keep the UI alive while the caller waits for its end.
Its result is answered to the caller and its errors are signaled again in the caller process.

```
ITProgressRunner default: (ITSpecProgressRunner application: anApplication)
```
"
Class {
	#name : 'ITSpecProgressRunner',
	#superclass : 'ITProgressRunner',
	#instVars : [
		'application'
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

{ #category : 'running' }
ITSpecProgressRunner >> run: aProgress [

	| job presenter window done result error app |
	app := self applicationFor: aProgress.
	done := Semaphore new.
	job := SpJob
		newTitle: aProgress title
		block: [ :aJob |
			[ result := aProgress block cull: aJob ]
				on: Error
				do: [ :anError | error := anError ] ].
	presenter := SpJobPresenter newApplication: app model: job.
	window := presenter asWindow
		title: aProgress title;
		owner: (aProgress parentWindow ifNil: [ app topWindow ]);
		whenOpenedDo: [ [ job run ] fork ];
		whenClosedDo: [ done signal ];
		yourself.
	job
		installOn: presenter announcer;
		whenChangedDo: [ presenter updatePresenter ];
		whenEndDo: [ window close ].
	window open.
	done wait.
	error ifNotNil: [ error signal ].
	^ result
]
