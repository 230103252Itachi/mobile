import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';

class AddEditScreen extends StatefulWidget {
  final Note? note;
  const AddEditScreen({Key? key, this.note}) : super(key: key);

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _storage = StorageService();

  bool _isSaving = false;
  late int _selectedColorValue;

  static const List<int> _presetColors = [
    0xFFFFFFFF,
    0xFFFFF9C4,
    0xFFE1F5FE,
    0xFFE8F5E9,
    0xFFFFEBEE,
    0xFFF3E5F5,
  ];

  @override
  void initState() {
    super.initState();

    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _selectedColorValue = widget.note!.colorValue;
    } else {
      _selectedColorValue = _presetColors[0];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    setState(() => _isSaving = true);

    if (widget.note == null) {
      final note = Note.create(
        title: title.isEmpty ? 'Untitled' : title,
        content: content,
        colorValue: _selectedColorValue,
      );
      await _storage.addNote(note);
    } else {
      final updated = Note(
        id: widget.note!.id,
        title: title.isEmpty ? 'Untitled' : title,
        content: content,
        createdAt: widget.note!.createdAt,
        colorValue: _selectedColorValue,
      );
      await _storage.updateNote(updated);
    }

    Navigator.pop(context, true);
  }

  Widget _colorPicker() {
    return Row(
      children: _presetColors.map((c) {
        bool selected = c == _selectedColorValue;
        return GestureDetector(
          onTap: () => setState(() => _selectedColorValue = c),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            width: selected ? 44 : 36,
            height: selected ? 44 : 36,
            decoration: BoxDecoration(
              color: Color(c),
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(color: Colors.black45, width: 2)
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.note != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Note' : 'New Note'),
        actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Title'),
            ),
            const SizedBox(height: 12),
            _colorPicker(),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _contentController,
                decoration: const InputDecoration(
                  hintText: 'Write your note...',
                  border: InputBorder.none,
                ),
                maxLines: null,
                expands: true,
              ),
            ),
            if (_isSaving) const LinearProgressIndicator(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _save,
        child: const Icon(Icons.check),
      ),
    );
  }
}
