import 'package:flutter/foundation.dart';

import '../models/note_item.dart';

/// In-memory note collection for quick personal notes in the Notes tab.
class NotesProvider extends ChangeNotifier {
  final List<NoteItem> _notes = [];
  int _nextId = 1;

  List<NoteItem> get notes => List.unmodifiable(_notes);
  int get count => _notes.length;

  bool addNote({required String title, required String content}) {
    final cleanTitle = title.trim();
    final cleanContent = content.trim();
    if (cleanTitle.isEmpty && cleanContent.isEmpty) return false;

    _notes.insert(
      0,
      NoteItem(
        id: 'note-${_nextId++}',
        title: cleanTitle.isEmpty ? 'Untitled note' : cleanTitle,
        content: cleanContent,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
    return true;
  }

  bool deleteNote(String noteId) {
    final previousLength = _notes.length;
    _notes.removeWhere((note) => note.id == noteId);
    if (_notes.length == previousLength) return false;
    notifyListeners();
    return true;
  }
}
