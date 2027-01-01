"
I am the undo and redo history of an `AlbTextEditor`.

I keep the changes of the text and the moves of the cursors as commands, which know how to undo and redo themselves.
I can be stopped with `#disable`, and `#canUndo` and `#canRedo` tell if there is something to undo or redo.

## Variables

### Instance variables

- **undoCommands** (`OrderedCollection of AlbTextEditorHistoryCommand`): the commands that can be undone, the last one first to be undone.
- **redoCommands** (`OrderedCollection of AlbTextEditorHistoryCommand`): the commands that were undone. A new command empties it.
- **isEnabled** (`Boolean`): false while I do not record the changes.
- **shouldGroup** (`Boolean`): true while the commands go into `currentGroup`, to be undone together.
- **currentGroup** (`AlbTextEditorHistoryCompositeCommand`): the commands of the last `#groupDuring:`.
"
Class {
	#name : #AlbTextEditorHistory,
	#superclass : #Object,
	#instVars : [
		'undoCommands',
		'redoCommands',
		'isEnabled',
		'shouldGroup',
		'currentGroup'
	],
	#category : #'Album-History'
}

{ #category : #private }
AlbTextEditorHistory >> addCommand: aCommand [
	isEnabled
		ifFalse: [ ^ self ].
		
	shouldGroup
		ifTrue: [ currentGroup addCommand: aCommand ]
		ifFalse: [ undoCommands add: aCommand ].
	redoCommands removeAll
]

{ #category : #testing }
AlbTextEditorHistory >> canRedo [
	"Return true if there is a change to redo, false otherwise"

	<return: #Boolean>
	^ redoCommands isNotEmpty
]

{ #category : #testing }
AlbTextEditorHistory >> canUndo [
	"Return true if there is a change to undo, false otherwise"

	<return: #Boolean>
	^ undoCommands isNotEmpty
]

{ #category : #'api - history' }
AlbTextEditorHistory >> cursorsMovedFrom: aCollectionOfFromIndices to: aCollectionOfToIndices [
	self addCommand: (AlbTextEditorHistoryCursorMovementCommand new
		fromIndices: aCollectionOfFromIndices;
		toIndices: aCollectionOfToIndices)
]

{ #category : #'api - history' }
AlbTextEditorHistory >> deletedTexts: aCollectionOfTexts undo: aCollectionOfUndoIndices redo: aCollectionOfRedoIndices [
	self addCommand: (AlbTextEditorHistoryDeletionCommand new
		texts: aCollectionOfTexts;
		undoIndices: aCollectionOfUndoIndices;
		redoIndices: aCollectionOfRedoIndices)
]

{ #category : #'api - history' }
AlbTextEditorHistory >> disable [
	"Stop recording the changes until I receive #enable, also when the editor gets another text.
	I forget the commands already recorded, because their indices would be wrong after a change that I do not record."

	isEnabled := false.
	self setUpToStart
]

{ #category : #'api - history' }
AlbTextEditorHistory >> disableDuring: aBlock [
	| wasEnabled |
	
	wasEnabled := isEnabled.
	isEnabled := false.
	
	aBlock ensure: [ isEnabled := wasEnabled ]
]

{ #category : #'api - history' }
AlbTextEditorHistory >> enable [
	"Record the changes again after a #disable"

	isEnabled := true
]

{ #category : #'api - history' }
AlbTextEditorHistory >> groupDuring: aBlock [

	| wasGrouped |
	isEnabled ifFalse: [ ^ aBlock value ].

	wasGrouped := shouldGroup.
	wasGrouped ifFalse: [
		currentGroup := AlbTextEditorHistoryCompositeCommand new.
		undoCommands add: currentGroup ].

	shouldGroup := true.
	aBlock ensure: [
		shouldGroup := wasGrouped.
		shouldGroup ifFalse: [
			currentGroup commands
				ifEmpty: [ undoCommands remove: currentGroup ifAbsent: [ ] ]
				ifNotEmpty: [ :theCommands |
					theCommands size = 1 ifTrue: [
						undoCommands remove: currentGroup ifAbsent: [ ].
						undoCommands addAll: theCommands ] ] ] ]
]

{ #category : #initialization }
AlbTextEditorHistory >> initialize [

	super initialize.
	isEnabled := true.
	self setUpToStart
]

{ #category : #'api - history' }
AlbTextEditorHistory >> insertedStrings: aCollectionOfStrings undo: aCollectionOfUndoIndices redo: aCollectionOfRedoIndices [
	self addCommand: (AlbTextEditorHistoryInsertionCommand new
		strings: aCollectionOfStrings;
		undoIndices: aCollectionOfUndoIndices;
		redoIndices: aCollectionOfRedoIndices)
]

{ #category : #'api - undo/redo' }
AlbTextEditorHistory >> redoOn: aTextEditor [

	redoCommands ifEmpty: [ ^ self ].
	"The command changes stack first, so that #canUndo and #canRedo are right for who is told of the change"
	undoCommands add: redoCommands removeLast.
	self disableDuring: [ undoCommands last redoOn: aTextEditor ]
]

{ #category : #initialization }
AlbTextEditorHistory >> setUpToStart [
	"Forget all the commands. I stay disabled if I was"

	undoCommands := OrderedCollection new.
	redoCommands := OrderedCollection new.

	"when set to false all commands are added individually, otherwise they end up in a composite group"
	shouldGroup := false.
	currentGroup := AlbTextEditorHistoryCompositeCommand new
]

{ #category : #'api - undo/redo' }
AlbTextEditorHistory >> undoOn: aTextEditor [

	undoCommands ifEmpty: [ ^ self ].
	"The command changes stack first, so that #canUndo and #canRedo are right for who is told of the change"
	redoCommands add: undoCommands removeLast.
	self disableDuring: [ redoCommands last undoOn: aTextEditor ]
]
