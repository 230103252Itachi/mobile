import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class StorageService {
  static const String _notesKey = 'quick_notes_notes';

  Future<List<Note>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_notesKey) ?? '';
    return Note.listFromJson(jsonString);
  }

  Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = Note.listToJson(notes);
    await prefs.setString(_notesKey, jsonString);
  }

  Future<void> addNote(Note note) async {
    final notes = await getNotes();
    notes.insert(0, note);
    await saveNotes(notes);
  }

  Future<void> updateNote(Note updated) async {
    final notes = await getNotes();
    final idx = notes.indexWhere((n) => n.id == updated.id);
    if (idx != -1) {
      notes[idx] = updated;
      await saveNotes(notes);
    }
  }

  Future<void> deleteNoteById(String id) async {
    final notes = await getNotes();
    notes.removeWhere((n) => n.id == id);
    await saveNotes(notes);
  }
}
