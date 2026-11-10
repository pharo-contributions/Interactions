Extension { #name : 'SpSelectDialog' }

{ #category : '*Interactions-Widgets' }
SpSelectDialog class >> for: aUIChoice [

	^ (self newApplication: aUIChoice application owner: aUIChoice parentWindow)
		  title: aUIChoice title;
		  items: aUIChoice items;
		  display: [ :item | aUIChoice displayBlock value: item ];
		  in: [ :dialog | aUIChoice message ifNotNil: [ :aString | dialog message: aString ] ];
		  yourself
]
