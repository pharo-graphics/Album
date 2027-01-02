"
I test how `AlbLineFlowLayout` puts the pieces of a text on lines when the text is wider than its editor.
"
Class {
	#name : #AlbLineFlowLayoutTest,
	#superclass : #TestCase,
	#category : #'Album-Tests-Layout'
}

{ #category : #helpers }
AlbLineFlowLayoutTest >> editorElementOn: aString width: aNumber [

	| element |
	element := aString asRopedText onAlbum.
	element extent: aNumber @ 100.
	element forceLayout.
	^ element
]

{ #category : #helpers }
AlbLineFlowLayoutTest >> linesOf: anEditorElement [
	"Return the text shown on each line of the first segment of the editor"

	| lines |
	lines := OrderedDictionary new.
	(self piecesOf: anEditorElement) do: [ :piece | lines at: piece position y update: [ :line | line , piece text asString ] initial: [ piece text asString ] ].
	^ lines values asArray
]

{ #category : #helpers }
AlbLineFlowLayoutTest >> piecesOf: anEditorElement [

	^ anEditorElement infinite children first children
]

{ #category : #tests }
AlbLineFlowLayoutTest >> test_cursor_at_the_end_of_a_full_line_is_inside_the_editor [

	| element width cursorElement |
	width := self widthOf: 'one'.
	element := self editorElementOn: 'one two' width: width.
	element editor navigator
		moveTo: 3;
		apply.
	element forceLayout.
	cursorElement := element infinite cursorElement.
	self assert: cursorElement parent identicalTo: (self piecesOf: element) second.
	self assert: cursorElement parent position y equals: 0.
	self assert: cursorElement parent position x + cursorElement bounds inParent right <= width
]

{ #category : #tests }
AlbLineFlowLayoutTest >> test_space_after_cut_stays_on_its_line [

	| element |
	element := self editorElementOn: 'one two' width: (self widthOf: 'one').
	self assert: (self linesOf: element) equals: #( 'one ' 'two' )
]

{ #category : #tests }
AlbLineFlowLayoutTest >> test_spaces_after_cut_stay_on_their_line [

	| element width |
	width := self widthOf: 'one '.
	element := self editorElementOn: 'one   two' width: width.
	self assert: (self linesOf: element) equals: #( 'one   ' 'two' ).
	self assert: ((self piecesOf: element) asArray allButLast allSatisfy: [ :piece | piece bounds inParent right <= width ])
]

{ #category : #helpers }
AlbLineFlowLayoutTest >> widthOf: aString [
	"Return the width that an editor needs to show the string on one line"

	^ (self piecesOf: (self editorElementOn: aString width: 1000)) sum: [ :piece | piece width ]
]
