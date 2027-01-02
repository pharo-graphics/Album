Class {
	#name : #AlbTextEditorHistoryTest,
	#superclass : #TestCase,
	#category : #'Album-Tests-TextEditor'
}

{ #category : #tests }
AlbTextEditorHistoryTest >> test_can_undo_and_redo [

	| editor |
	editor := 'abcdef' asRopedText onAlbum editor.
	self deny: editor history canUndo.
	self deny: editor history canRedo.
	editor text delete: 1 to: 2.
	self assert: editor history canUndo.
	self deny: editor history canRedo.
	editor undo.
	self deny: editor history canUndo.
	self assert: editor history canRedo
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_can_undo_and_redo_when_told_of_a_change [

	| editor states |
	editor := 'abcdef' asRopedText onAlbum editor.
	states := OrderedCollection new.
	editor text delete: 1 to: 2.
	editor addEventHandler: (BlEventHandler
		 on: AlbTextEditedEvent
		 do: [ states add: editor history canUndo -> editor history canRedo ]).
	editor undo.
	editor redo.
	self assert: states asArray equals: {
		(false -> true).
		(true -> false) }
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_cannot_undo_when_told_of_a_deletion_not_recorded [

	| editor states |
	editor := 'abcdef' asRopedText onAlbum editor.
	states := OrderedCollection new.
	editor history disable.
	editor addEventHandler: (BlEventHandler
		 on: AlbTextEditedEvent
		 do: [ states add: editor history canUndo ]).
	editor deleter
		from: 0 to: 2;
		delete.
	self assert: states asArray equals: #( false )
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_cannot_undo_when_told_of_the_undo_of_an_insertion [

	| editor states |
	editor := 'abcdef' asRopedText onAlbum editor.
	states := OrderedCollection new.
	editor inserter
		atEnd;
		string: 'g';
		insert.
	editor addEventHandler: (BlEventHandler
		 on: AlbTextEditedEvent
		 do: [ states add: editor history canUndo ]).
	editor undo.
	self assert: states asArray equals: #( false )
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_disabled_history_records_nothing [

	| editor |
	editor := 'abcdef' asRopedText onAlbum editor.
	editor history disable.
	editor text delete: 1 to: 2.
	self deny: editor history canUndo.
	editor history enable.
	editor text delete: 1 to: 2.
	self assert: editor history canUndo
]

{ #category : #tests }
AlbTextEditorHistoryTest >> test_disabled_history_stays_disabled_with_a_new_text [

	| editor |
	editor := 'abcdef' asRopedText onAlbum editor.
	editor history disable.
	editor text: 'another' asRopedText.
	editor text delete: 1 to: 2.
	self deny: editor history canUndo
]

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
