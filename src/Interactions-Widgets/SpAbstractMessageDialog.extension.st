Extension { #name : 'SpAbstractMessageDialog' }

{ #category : '*Interactions-Widgets' }
SpAbstractMessageDialog >> message [
	"The message is in a text presenter up to Pharo 14, in a label presenter since Pharo 15"

	^ (label respondsTo: #label)
		  ifTrue: [ label label ]
		  ifFalse: [ label text ]
]
