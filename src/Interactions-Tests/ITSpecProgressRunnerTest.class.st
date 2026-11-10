Class {
	#name : 'ITSpecProgressRunnerTest',
	#superclass : 'TestCase',
	#instVars : [
		'application',
		'runner'
	],
	#category : 'Interactions-Tests',
	#package : 'Interactions-Tests'
}

{ #category : 'private' }
ITSpecProgressRunnerTest >> runProgress: aBlock [

	^ ITProgressRunner
		use: runner
		during: [
			ITProgress new
				title: 'test';
				block: aBlock;
				run ]
]

{ #category : 'running' }
ITSpecProgressRunnerTest >> setUp [

	super setUp.
	application := SpApplication new.
	runner := ITSpecProgressRunner application: application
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
ITSpecProgressRunnerTest >> testJobWithoutValueIsNotAnimated [
	"The animation of an indeterminate progress bar slows down the job"

	| state |
	self runProgress: [ :job |
		state := (runner panel jobPresenters first instVarNamed: #progressBar) state ].

	self assert: state class equals: SpFixedProgressBarState.
	self assert: state value equals: 0
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testNestedProgressIsRemovedFromTheWindowAtItsEnd [

	| jobs |
	self runProgress: [ :job |
		ITProgress new
			title: 'inner';
			block: [ :inner | 42 ];
			run.
		jobs := runner panel jobPresenters size ].

	self assert: jobs equals: 1
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testNestedProgressIsShownInTheSameWindow [
	"The nested progress is displayed below the one it is run in"

	| windows titles |
	self runProgress: [ :job |
		ITProgress new
			title: 'inner';
			block: [ :inner |
				windows := application windows size.
				titles := runner panel jobPresenters collect: [ :each | each model title ] ];
			run ].

	self assert: windows equals: 1.
	self assert: titles asArray equals: #( 'test' 'inner' )
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testPanelIsReleasedAtTheEnd [

	self runProgress: [ :job | self assert: runner panel isNotNil ].
	self assert: runner panel isNil.

	[ self runProgress: [ :job | 1 / 0 ] ] on: ZeroDivide do: [ :error | "expected" ].
	self assert: runner panel isNil
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testProgressDialogHasNoButton [
	"The progress window is closed when the job ends"

	self assert: ITProgressPanelPresenter new asModalWindow buttons isEmpty
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testProgressFromAForkedProcessIsShownInTheSameWindow [
	"The window is the one of the runner, whatever the process running the progress"

	| windows titles |
	self runProgress: [ :job |
		| done |
		done := Semaphore new.
		[ [ ITProgressRunner use: runner during: [
				ITProgress new
					title: 'inner';
					block: [ :inner |
						windows := application windows size.
						titles := runner panel jobPresenters collect: [ :each | each model title ] ];
					run ] ] ensure: [ done signal ] ] fork.
		done wait ].

	self assert: windows equals: 1.
	self assert: titles asArray equals: #( 'test' 'inner' )
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testRunAnswersTheBlockResult [

	self assert: (self runProgress: [ :job | job label: 'working'. 42 ]) equals: 42
]

{ #category : 'tests' }
ITSpecProgressRunnerTest >> testUIKeepsRunningDuringAProgressStartedFromTheUIProcess [
	"Waiting for the job blocked the UI process: the progress window was not drawn"

	| uiIsRunning finished |
	UIManager default uiProcess ifNil: [ ^ self skip: 'Needs a UI process' ].
	uiIsRunning := false.
	finished := Semaphore new.
	UIManager default defer: [
			[
				self runProgress: [ :job |
						| ping |
						ping := Semaphore new.
						UIManager default defer: [ ping signal ].
						uiIsRunning := (ping waitTimeoutMilliseconds: 2000) not ] ] ensure: [ finished signal ] ].

	self deny: (finished waitTimeoutSeconds: 10).
	self assert: uiIsRunning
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
