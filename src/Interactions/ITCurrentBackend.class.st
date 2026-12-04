"
I hold the backend used by interactions of the current process. I answer `SpecInteraction default` when none is set.
"
Class {
	#name : 'ITCurrentBackend',
	#superclass : 'DynamicVariable',
	#category : 'Interactions',
	#package : 'Interactions'
}

{ #category : 'accessing' }
ITCurrentBackend >> default [

	^ SpecInteraction default
]
