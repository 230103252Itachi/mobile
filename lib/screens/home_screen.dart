import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import 'add_edit_screen.dart';
import 'package:intl/intl.dart';

enum SortOption { newest, oldest, titleAsc, titleDesc, color }

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  List<Note> _notes = [];
  List<Note> _filtered = [];
  bool _loading = true;
  SortOption _sortBy = SortOption.newest;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNotes();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = List.from(_notes);
      } else {
        _filtered = _notes.where((n) {
          return n.title.toLowerCase().contains(q) ||
              n.content.toLowerCase().contains(q);
        }).toList();
      }
      _applySorting();
    });
  }

  Future<void> _loadNotes() async {
    setState(() {
      _loading = true;
    });
    final notes = await _storage.getNotes();
    setState(() {
      _notes = notes;
      _filtered = List.from(notes);
      _applySorting();
      _loading = false;
    });
  }

  void _applySorting() {
    switch (_sortBy) {
      case SortOption.newest:
        _filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortOption.oldest:
        _filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case SortOption.titleAsc:
        _filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case SortOption.titleDesc:
        _filtered.sort(
          (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()),
        );
        break;
      case SortOption.color:
        _filtered.sort((a, b) => a.colorValue.compareTo(b.colorValue));
        break;
    }
  }

  Future<void> _openAdd() async {
    final changed = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddEditScreen()));
    if (changed == true) await _loadNotes();
  }

  Future<void> _openEdit(Note note) async {
    final changed = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => AddEditScreen(note: note)));
    if (changed == true) await _loadNotes();
  }

  Future<void> _confirmDelete(Note note) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This will permanently delete the note.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (res == true) {
      await _storage.deleteNoteById(note.id);
      await _loadNotes();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Deleted')));
    }
  }

  String _preview(Note n) {
    final lines = n.content.trim().split('\n');
    if (lines.isEmpty) return '';
    return lines.first;
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final fmt = (now.difference(dt).inDays == 0)
        ? DateFormat.Hm()
        : DateFormat.yMMMd().add_jm();
    return fmt.format(dt);
  }

  void _onSortSelected(SortOption option) {
    setState(() {
      _sortBy = option;
      _applySorting();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Notes'),
        actions: [
          PopupMenuButton<SortOption>(
            onSelected: _onSortSelected,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: SortOption.newest,
                child: Text('Sort: Newest'),
              ),
              const PopupMenuItem(
                value: SortOption.oldest,
                child: Text('Sort: Oldest'),
              ),
              const PopupMenuItem(
                value: SortOption.titleAsc,
                child: Text('Sort: Title A→Z'),
              ),
              const PopupMenuItem(
                value: SortOption.titleDesc,
                child: Text('Sort: Title Z→A'),
              ),
              const PopupMenuItem(
                value: SortOption.color,
                child: Text('Sort: Color'),
              ),
            ],
            icon: const Icon(Icons.sort),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 8.0,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          FocusScope.of(context).unfocus();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _filtered.isEmpty
          ? const Center(child: Text('No notes yet. Tap + to add one.'))
          : ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final note = _filtered[index];
                return ListTile(
                  onTap: () => _openEdit(note),
                  onLongPress: () => _confirmDelete(note),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color(note.colorValue),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black12),
                    ),
                  ),
                  title: Text(
                    note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    _preview(note),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    _formatDate(note.createdAt),
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        child: const Icon(Icons.add),
      ),
    );
  }
}
