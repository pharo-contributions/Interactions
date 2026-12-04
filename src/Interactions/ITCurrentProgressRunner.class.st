"
I hold the progress runner used by the current process. I answer `ITProgressRunner default` when none is set.
"
Class {
	#name : 'ITCurrentProgressRunner',
	#superclass : 'DynamicVariable',
	#category : 'Interactions',
	#package : 'Interactions'
}

{ #category : 'accessing' }
ITCurrentProgressRunner >> default [

	^ ITProgressRunner default
]
