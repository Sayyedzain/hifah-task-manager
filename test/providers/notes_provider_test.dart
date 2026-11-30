import 'package:flutter_test/flutter_test.dart';
import 'package:hifah_task_manager/providers/notes_provider.dart';

void main() {
  group('NotesProvider', () {
    late NotesProvider provider;

    setUp(() => provider = NotesProvider());

    test('creates notes and lists newest first', () {
      expect(provider.addNote(title: 'Meeting', content: 'Discuss next sprint'), isTrue);
      expect(provider.addNote(title: 'Ideas', content: 'Try a new layout'), isTrue);

      expect(provider.notes, hasLength(2));
      expect(provider.notes.first.title, 'Ideas');
      expect(provider.count, 2);
    });

    test('rejects empty notes', () {
      expect(provider.addNote(title: '  ', content: '  '), isFalse);
      expect(provider.notes, isEmpty);
    });

    test('deletes an existing note', () {
      provider.addNote(title: 'Delete me', content: 'Temporary note');
      final id = provider.notes.single.id;

      expect(provider.deleteNote(id), isTrue);
      expect(provider.notes, isEmpty);
      expect(provider.deleteNote(id), isFalse);
    });
  });
}
