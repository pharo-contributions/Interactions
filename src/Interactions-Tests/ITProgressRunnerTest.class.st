Class {
	#name : 'ITProgressRunnerTest',
	#superclass : 'TestCase',
	#category : 'Interactions-Tests',
	#package : 'Interactions-Tests'
}

{ #category : 'private' }
ITProgressRunnerTest >> newProgressDoing: aBlock [

	^ ITProgress new
		title: 'test';
		block: aBlock;
		yourself
]

{ #category : 'tests' }
ITProgressRunnerTest >> testDefaultRunnerIsUsedWhenNoneIsSet [

	self assert: ITProgressRunner current identicalTo: ITProgressRunner default
]

{ #category : 'tests' }
ITProgressRunnerTest >> testErrorIsSignaledToTheCaller [

	self
		should: [ (self newProgressDoing: [ :job | 1 / 0 ]) run ]
		raise: ZeroDivide
]

{ #category : 'tests' }
ITProgressRunnerTest >> testRunAnswersTheBlockResult [

	self assert: (self newProgressDoing: [ :job | 42 ]) run equals: 42
]

{ #category : 'tests' }
ITProgressRunnerTest >> testRunGivesAJobToTheBlock [

	| progress |
	progress := self newProgressDoing: [ :job |
		job max: 10; currentValue: 5.
		job progress ].
	self assert: progress run equals: 1 / 2
]

{ #category : 'tests' }
ITProgressRunnerTest >> testRunsTheBlockOnce [

	| count |
	count := 0.
	(self newProgressDoing: [ :job | count := count + 1 ]) run.
	self assert: count equals: 1
]

{ #category : 'tests' }
ITProgressRunnerTest >> testUseDuringSetsTheRunnerOfTheCurrentProcess [

	| runner |
	runner := ITProgressRunner new.
	ITProgressRunner
		use: runner
		during: [ self assert: ITProgressRunner current identicalTo: runner ].
	self assert: ITProgressRunner current identicalTo: ITProgressRunner default
]
