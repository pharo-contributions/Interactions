"
I am a backend for tests: I open nothing and answer what the user is supposed to answer.
The answer is validated as a real dialog would do: I signal `ITInvalidAnswer` if it is not valid.
The interactions used are the real ones, and I keep them so that tests can check them.

```
| backend |
backend := ITTestBackend answering: 'myImage'.
ITUserInteraction
	useBackend: backend
	during: [ ITRequest new message: 'Name?'; request ].
backend interactions first message
```
"
Class {
	#name : 'ITTestBackend',
	#superclass : 'Object',
	#instVars : [
		'answer',
		'interactions'
	],
	#category : 'Interactions',
	#package : 'Interactions'
}

{ #category : 'instance creation' }
ITTestBackend class >> answering: anObject [

	^ self new
		answer: anObject;
		yourself
]

{ #category : 'accessing' }
ITTestBackend >> answer: anObject [

	answer := anObject
]

{ #category : 'initialization' }
ITTestBackend >> initialize [

	super initialize.
	interactions := OrderedCollection new
]

{ #category : 'accessing' }
ITTestBackend >> interactions [

	^ interactions
]

{ #category : 'running' }
ITTestBackend >> openModal [
	"A real dialog stays open on an invalid answer: fail instead of waiting forever. No answer means cancel, not validated"

	answer ifNil: [ ^ nil ].
	(interactions last isValid: answer)
		ifFalse: [ ITInvalidAnswer signal: answer printString , ' is not a valid answer' ].
	^ answer
]

{ #category : 'querying' }
ITTestBackend >> widgetFor: aUserInteraction [
	"I am also the widget: nothing to open"

	interactions add: aUserInteraction.
	^ self
]
