Extension { #name : 'SpConfirmDialog' }

{ #category : '*Interactions-Widgets' }
SpConfirmDialog class >> for: aConfirmation [

	^ (self newApplication: aConfirmation application owner: aConfirmation parentWindow)
		  title: aConfirmation title;
		  acceptLabel: aConfirmation yesLabel;
		  cancelLabel: aConfirmation noLabel;
		  in: [ :dialog | aConfirmation message ifNotNil: [ :aString | dialog message: aString ] ];
		  yourself
]
