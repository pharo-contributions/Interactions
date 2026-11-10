Extension { #name : 'SpInformDialog' }

{ #category : '*Interactions-Widgets' }
SpInformDialog class >> for: anITInformation [

	^ (self newApplication: anITInformation application owner: anITInformation parentWindow)
		title: anITInformation title;
		in: [ :dialog | anITInformation message ifNotNil: [ :aString | dialog message: aString ] ];
		yourself
]
