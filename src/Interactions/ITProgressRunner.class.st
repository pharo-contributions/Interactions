"
I run the block of an `ITProgress` and display its progress.

I run the block synchronously, in the caller process, as a `Job`: the progress is displayed by the job announcer subscribers (e.g. the Morphic world).
Subclasses display the progress in another way (e.g. a Spec window, a console progress bar).

The runner used is the one set for the current process (see #use:during:), or the default one (see #default:).
"
Class {
	#name : 'ITProgressRunner',
	#superclass : 'Object',
	#classVars : [
		'Default'
	],
	#category : 'Interactions',
	#package : 'Interactions'
}

{ #category : 'accessing' }
ITProgressRunner class >> current [

	^ ITCurrentProgressRunner value
]

{ #category : 'accessing' }
ITProgressRunner class >> default [

	^ Default ifNil: [ Default := ITProgressRunner new ]
]

{ #category : 'accessing' }
ITProgressRunner class >> default: aProgressRunner [

	Default := aProgressRunner
]

{ #category : 'accessing' }
ITProgressRunner class >> use: aProgressRunner during: aBlock [

	^ ITCurrentProgressRunner value: aProgressRunner during: aBlock
]

{ #category : 'accessing' }
ITProgressRunner >> application [
	"The application displaying the progress, if any"

	^ nil
]

{ #category : 'private' }
ITProgressRunner >> newJobFor: aProgress [

	^ (Job block: aProgress block)
		title: aProgress title;
		yourself
]

{ #category : 'running' }
ITProgressRunner >> run: aProgress [

	^ (self newJobFor: aProgress) run
]
