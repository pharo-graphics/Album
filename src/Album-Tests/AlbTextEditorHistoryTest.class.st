Class {
	#name : #AlbTextEditorHistoryTest,
	#superclass : #TestCase,
	#category : #'Album-Tests-TextEditor'
}

{ #category : #tests }
AlbTextEditorHistoryTest >> test_insert_at_two_indices_and_undo_then_redo [

	| editorElement editor |
	editorElement := 'abcdef' asRopedText onAlbum.
	editor := editorElement editor.
	editor inserter
		at: 1;
		at: 3;
		string: 'X';
		insert.
	self assert: editor text asString equals: 'aXbcXdef'.
	editor undo.
	self assert: editor text asString equals: 'abcdef'.
	editor redo.
	self assert: editor text asString equals: 'aXbcXdef'
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_insert_one_char_and_undo [

	| editorElement editor |
	editorElement := '' asRopedText onAlbum.
	editor := editorElement editor.
	editor inserter
		at: 0;
		string: 'A';
		insert.
	self assert: editor text asString equals: 'A'.
	editor undo.
	self assert: editor text asString equals: ''.
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_insert_one_char_and_undo_then_redo [

	| editorElement editor |
	editorElement := '' asRopedText onAlbum.
	editor := editorElement editor.
	editor inserter
		at: 0;
		string: 'A';
		insert.
	editor undo.
	editor redo.
	self assert: editor text asString equals: 'A'.
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_insert_open_close_parentheses_with_selection_and_undo [

	| editorElement editor |
	editorElement := '' asRopedText onAlbum.
	editor := editorElement editor.
	editor inserter
		at: 0;
		string: 'abc';
		insert.
	editor selecter all select.
	editor inserter
		atCursor;
		string: '(';
		withoutSelectionDelete;
		surroundings:
			(AlbTextEditorSurroundMap newFromArray: { '('. ')'. nil });
		insert.
	self assert: editor text asString equals: '(abc)'.
	editor undo.
	self assert: editor text asString equals: 'abc'.
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_insert_open_close_parentheses_with_selection_and_undo_then_redo [

	| editorElement editor |
	editorElement := '' asRopedText onAlbum.
	editor := editorElement editor.
	editor inserter
		at: 0;
		string: 'abc';
		insert.
	editor selecter all select.
	editor inserter
		atCursor;
		string: '(';
		withoutSelectionDelete;
		surroundings: (AlbTextEditorSurroundMap newFromArray: { '('. ')'. nil });
		insert.
	self assert: editor text asString equals: '(abc)'.
	editor undo.
	self assert: editor text asString equals: 'abc'.
	editor redo.
	self assert: editor text asString equals: '(abc)'
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_insert_select_remove_and_undo_then_redo2 [

	| editorElement editor s |
	s := 'to be selected and removed'.
	editorElement := s asRopedText onAlbum.
	editor := editorElement editor.
	self assert: editor text asString equals: s.
	editor selecter
		all;
		select.
	editor deleter
		selected;
		delete.

	self assert: editor text asString equals: ''.
	editor undo.
	self assert: editor text asString equals: s.
	editor redo.
	self assert: editor text asString equals: ''.
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_insert_select_remove_and_undo_then_redo3 [

	| editorElement editor s |
	s := 'to be selected and removed'.
	editorElement := s asRopedText onAlbum.
	editor := editorElement editor.
	self assert: editor text asString equals: s.
	editor selecter
		all;
		select.
	editor inserter
		string: 'X';
		insert.
	self assert: editor text asString equals: 'X'.
	editor undo.
	self assert: editor text isEmpty.
	editor undo.
	self assert: editor text asString equals: s.
	editor redo.
	self assert: editor text isEmpty.
	editor redo.
	self assert: editor text asString equals: 'X'.
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_replace_text_from_inserted_event [

	| editorElement editor |
	editorElement := '' asRopedText onAlbum.
	editor := editorElement editor.
	editor addEventHandler: (BlEventHandler
		on: AlbTextInsertedEvent
		do: [ :evt |
			editorElement text: (String new: evt text size withAll: $*) asRopedText ]).

	editor inserter
		at: 0;
		string: 'A';
		insert.

	self assert: editor text asString equals: '*'
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_undo_deletion_moves_cursor_after_text [

	| editor |
	editor := 'abcdef' asRopedText onAlbum editor.
	editor navigator
		moveTo: 1;
		apply.
	editor text delete: 2 to: 4.
	editor undo.
	self assert: editor cursor position equals: 4
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_undo_deletion_restores_attributes [

	| editor attribute |
	editor := 'abcdef' asRopedText onAlbum editor.
	attribute := BlTextForegroundAttribute paint: Color red.
	editor text attribute: attribute from: 2 to: 3.
	editor deleter
		from: 1 to: 5;
		delete.
	editor undo.
	self assert: editor text asString equals: 'abcdef'.
	self assert: ((1 to: 6) select: [ :index | (editor text attributesAt: index) includes: attribute ]) equals: #( 2 3 )
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_undo_replacement_restores_attributes [

	| editor |
	editor := 'plain' asRopedText onAlbum editor.
	editor text delete: 1 to: 5.
	editor text insertText: 'bold' asRopedText bold at: 0.
	editor undo.
	editor undo.
	self assert: editor text asString equals: 'plain'.
	self assertEmpty: (editor text attributesAt: 1)
]
