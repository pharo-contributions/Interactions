"
I display the progress of a job in an `ITProgressPanelPresenter`.

I never use an indeterminate progress bar: a job without value is displayed at 0%.
The animation of an indeterminate progress bar redraws the window 50 times per second, and each display of the window can block the whole VM until the next screen refresh (SDL2 on macOS). A job waiting for the network (e.g. connecting, waiting for a response) is then many times slower.
"
Class {
	#name : 'ITJobPresenter',
	#superclass : 'SpJobPresenter',
	#category : 'Interactions-Widgets',
	#package : 'Interactions-Widgets'
}

{ #category : 'updating' }
ITJobPresenter >> updatePresenter [

	model ifNil: [ ^ self ].
	progressLabel label: model title.
	progressBar
		fixedAt: model progress;
		refresh
]
