Extension { #name : 'SpRequestDialog' }

{ #category : '*Interactions-Widgets' }
SpRequestDialog class >> for: aRequest [

	^ (self newApplication: aRequest application owner: aRequest parentWindow)
		title: aRequest title;
		text: aRequest initialAnswer;
		validateAnswer: aRequest validationBlock;
		in: [ :dialog | aRequest message ifNotNil: [ :aString | dialog message: aString ] ];
		yourself
]
