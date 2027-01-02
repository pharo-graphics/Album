Class {
	#name : #AlbTextEditorHistoryDeletionCommand,
	#superclass : #AlbTextEditorHistoryCommand,
	#instVars : [
		'texts',
		'undoIndices',
		'redoIndices'
	],
	#category : #'Album-History'
}

{ #category : #accessing }
AlbTextEditorHistoryDeletionCommand >> redoIndices [
	^ redoIndices
]

{ #category : #accessing }
AlbTextEditorHistoryDeletionCommand >> redoIndices: anObject [
	redoIndices := anObject
]

{ #category : #'api - undo/redo' }
AlbTextEditorHistoryDeletionCommand >> redoOn: aTextEditor [
	| aDeleter |
	aTextEditor deselecter all deselect.
	
	aDeleter := aTextEditor deleter.
	texts
		with: redoIndices
		do: [ :eachText :eachIndex | aDeleter from: eachIndex -1 to: eachIndex + eachText size -1 ].
	
	aDeleter delete
]

{ #category : #accessing }
AlbTextEditorHistoryDeletionCommand >> texts [
	^ texts
]

{ #category : #accessing }
AlbTextEditorHistoryDeletionCommand >> texts: anObject [
	texts := anObject
]

{ #category : #accessing }
AlbTextEditorHistoryDeletionCommand >> undoIndices [
	^ undoIndices
]

{ #category : #accessing }
AlbTextEditorHistoryDeletionCommand >> undoIndices: anObject [
	undoIndices := anObject
]

{ #category : #'api - undo/redo' }
AlbTextEditorHistoryDeletionCommand >> undoOn: aTextEditor [

	| inserter |
	aTextEditor deselecter all deselect.
	inserter := aTextEditor inserter.
	"The inserter would only insert the characters, which take the attributes of the text around them"
	texts reverseWith: undoIndices do: [ :text :index |
		aTextEditor text insertText: text at: index - 1.
		inserter privateUpdateCursorsAfterInsertion: text at: index - 1 ]
]
