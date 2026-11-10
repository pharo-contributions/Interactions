"
I am the entity in charge of receiving User interactions and convert them to Spec widgets.
I use double dispatch on User interactions entity.
"
Class {
	#name : 'SpecInteraction',
	#superclass : 'Object',
	#classInstVars : [
		'default'
	],
	#category : 'Interactions-Widgets',
	#package : 'Interactions-Widgets'
}

{ #category : 'accessing' }
SpecInteraction class >> default [

	^ default ifNil:[ default := self new ]
]

{ #category : 'querying' }
SpecInteraction >> widgetFor: aUserInteraction [

	^ aUserInteraction widgetFor: self
]

{ #category : 'accessing' }
SpecInteraction >> widgetForConfirmation: aConfirmation [

	^ SpConfirmDialog for: aConfirmation
]

{ #category : 'accessing' }
SpecInteraction >> widgetForFileRequest: aFileRequest [
	| fileDialog |

	fileDialog := (aFileRequest application ifNil: [ SpApplication defaultApplication ]) newOpenFile.

	aFileRequest isForFileOpening
		ifTrue: [ fileDialog beOpenFile ]
		ifFalse: [ fileDialog beOpenDirectory ].
	
	aFileRequest title ifNotNil: [ :title | fileDialog title: title ].
	aFileRequest parentWindow ifNotNil: [ :window | fileDialog parentWindow: window ].
	aFileRequest currentFolder ifNotNil: [ :folder | fileDialog path: folder ].
	aFileRequest filter 
		ifNotNil: [ :filter | fileDialog addFilter: filter ].

	^ fileDialog
]

{ #category : 'accessing' }
SpecInteraction >> widgetForInformation: anITInformation [ 

	^ SpInformDialog for: anITInformation
]

{ #category : 'accessing' }
SpecInteraction >> widgetForRequest: aRequest [

	^ SpRequestDialog for: aRequest
]

{ #category : 'accessing' }
SpecInteraction >> widgetForUIChoice: aUIChoice [

	^ SpSelectDialog for: aUIChoice
]
