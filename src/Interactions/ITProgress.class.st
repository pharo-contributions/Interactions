"
I show the user the progress of a task.

Use #run to execute my block: the current progress runner (see `ITProgressRunner`) decides how the progress is displayed.
"
Class {
	#name : 'ITProgress',
	#superclass : 'ITUserInteraction',
	#instVars : [
		'string',
		'block'
	],
	#category : 'Interactions',
	#package : 'Interactions'
}

{ #category : 'accessing' }
ITProgress >> block [

	^ block
]

{ #category : 'accessing' }
ITProgress >> block: aBlock [
	"aBlock receives a job to report its progress (#title:, #label:, #max:, #currentValue:, #progress:).
	For example:
	[ :job |
		#(one two three) do: [ :info |
			job label: info.
			(Delay forSeconds: 1) wait ] ]"

	block := aBlock
]

{ #category : 'action' }
ITProgress >> informUserDuring [
	^ UIManager default informUser: string during: block
]

{ #category : 'action' }
ITProgress >> informUserDuringBlock [
	^ UIManager default informUserDuring: block
]

{ #category : 'action' }
ITProgress >> run [
	"Run my block and answer its result. Errors raised by the block are signaled to the caller"

	^ ITProgressRunner current run: self
]

{ #category : 'accessing' }
ITProgress >> string: aString [
	string := aString
]

{ #category : 'accessing' }
ITProgress >> title [

	^ super title ifNil: [ string ]
]
