Class {
	#name : 'ITSpecProgressRunnerTest',
	#superclass : 'TestCase',
	#instVars : [
		'application'
	],
	#category : 'Interactions-Tests',
	#package : 'Interactions-Tests'
}

{ #category : 'private' }
ITSpecProgressRunnerTest >> runProgress: aBlock [

	^ ITProgressRunner
		use: (ITSpecProgressRunner application: application)
		during: [
			ITProgress new
				title: 'test';
				block: aBlock;
				run ]
]

{ #category : 'running' }
ITSpecProgressRunnerTest >> setUp [

	super setUp.
	application := SpApplication new
]

{ #category : 'running' }
ITSpecProgressRunnerTest >> tearDown [

	application windows copy do: [ :each | each close ].
	super tearDown
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testErrorIsSignaledToTheCaller [

	self should: [ self runProgress: [ :job | 1 / 0 ] ] raise: ZeroDivide
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testRunAnswersTheBlockResult [

	self assert: (self runProgress: [ :job | job label: 'working'. 42 ]) equals: 42
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testWindowIsClosedAfterAnError [

	[ self runProgress: [ :job | 1 / 0 ] ] on: ZeroDivide do: [ :error | "expected" ].
	self assert: application windows isEmpty
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testWindowIsClosedAtTheEnd [

	self runProgress: [ :job | 42 ].
	self assert: application windows isEmpty
]
