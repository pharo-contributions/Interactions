"
I test that interactions run through the current backend.
"
Class {
	#name : 'ITTestBackendTest',
	#superclass : 'TestCase',
	#category : 'Interactions-Tests',
	#package : 'Interactions-Tests'
}

{ #category : 'tests' }
ITTestBackendTest >> testBackendIsRestoredAfterUse [

	ITUserInteraction useBackend: ITTestBackend new during: [ ].

	self assert: ITRequest new backend identicalTo: SpecInteraction default
]

{ #category : 'tests' }
ITTestBackendTest >> testDefaultBackendIsSpec [

	self assert: ITRequest new backend identicalTo: SpecInteraction default
]

{ #category : 'tests' }
ITTestBackendTest >> testInteractionIsKept [
	"The backend keeps the interactions it receives, the very objects created by the code under test,
	so that tests can check what the user would have been shown, e.g.:
		backend interactions first message"

	| backend request |
	backend := ITTestBackend answering: 'foo'.
	request := ITRequest new message: 'Name?'; yourself.

	ITUserInteraction useBackend: backend during: [ request request ].

	self assert: backend interactions first identicalTo: request
]

{ #category : 'tests' }
ITTestBackendTest >> testCancelIsNotValidated [

	| answer |
	answer := ITUserInteraction
		useBackend: (ITTestBackend answering: nil)
		during: [ ITRequest new validateAnswer: [ :text | false ]; request ].

	self assert: answer isNil
]

{ #category : 'tests' }
ITTestBackendTest >> testInvalidAnswerSignalsAnError [

	self
		should: [
			ITUserInteraction
				useBackend: (ITTestBackend answering: 'foo')
				during: [ ITRequest new validateAnswer: [ :text | text = 'bar' ]; request ] ]
		raise: ITInvalidAnswer
]

{ #category : 'tests' }
ITTestBackendTest >> testValidAnswerIsAnswered [

	| answer |
	answer := ITUserInteraction
		useBackend: (ITTestBackend answering: 'foo')
		during: [ ITRequest new validateAnswer: [ :text | text = 'foo' ]; request ].

	self assert: answer equals: 'foo'
]

{ #category : 'tests' }
ITTestBackendTest >> testRequestAnswersTheGivenAnswer [

	| answer |
	answer := ITUserInteraction
		useBackend: (ITTestBackend answering: 'foo')
		during: [ ITRequest new request ].

	self assert: answer equals: 'foo'
]
