import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/note_item.dart';
import '../providers/notes_provider.dart';
import '../widgets/app_background.dart';
import '../widgets/app_back_button.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<NotesScreen> createState() => NotesScreenState();
}

class NotesScreenState extends State<NotesScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  bool _showComposer = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
  }

  /// Opens the note composer. Called by the shared bottom navigation FAB.
  void openComposer() {
    if (_showComposer) return;
    setState(() => _showComposer = true);
  }

  void _closeComposer() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _showComposer = false;
      _errorText = null;
      _titleController.clear();
      _contentController.clear();
    });
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty && content.isEmpty) {
      setState(() => _errorText = 'Write a title or some note content first.');
      return;
    }

    final saved = context.read<NotesProvider>().addNote(
      title: title,
      content: content,
    );
    if (saved) {
      _closeComposer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note saved.')),
      );
    }
  }

  void _deleteNote(NoteItem note) {
    context.read<NotesProvider>().deleteNote(note.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note deleted.')),
    );
  }

  String _dateLabel(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notes = context.select<NotesProvider, List<NoteItem>>(
      (provider) => provider.notes,
    );

    return Stack(
      children: [
        AppBackground(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 18, 16),
                child: Row(
                  children: [
                    if (widget.onBack != null) ...[
                      AppBackButton(onPressed: widget.onBack!, tooltip: 'Go to previous screen'),
                      const SizedBox(width: 12),
                    ],
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('My Notes', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: AppColors.ink)),
                          SizedBox(height: 3),
                          Text('Keep your ideas in one place.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: notes.isEmpty
                    ? const _EmptyNotesState()
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 115),
                        itemCount: notes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => _NoteCard(
                          note: notes[index],
                          dateLabel: _dateLabel(notes[index].createdAt),
                          onDelete: () => _deleteNote(notes[index]),
                        ),
                      ),
              ),
            ],
          ),
        ),
        Positioned.fill(
          child: Offstage(
            offstage: !_showComposer,
            child: _noteComposer(context),
          ),
        ),
      ],
    );
  }

  Widget _noteComposer(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;

    return Material(
      color: Colors.black.withValues(alpha: .36),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final isTablet = viewport.maxWidth >= AppDimensions.tabletBreakpoint;
            final panelWidth = math.min(
              isTablet ? AppDimensions.popupMaxWidth : viewport.maxWidth,
              viewport.maxWidth - (isTablet ? 64.0 : 0.0),
            );
            final usableHeight = math.max(
              280.0,
              viewport.maxHeight - (isTablet ? 48.0 : 12.0),
            );
            final maxPanelHeight = math.min(
              usableHeight * (isTablet ? .88 : .92),
              isTablet ? 760.0 : viewport.maxHeight,
            );

            return Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _closeComposer,
                    child: const SizedBox.expand(),
                  ),
                ),
                Align(
                  alignment: isTablet ? Alignment.center : Alignment.bottomCenter,
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.only(bottom: viewInsets.bottom),
                    child: SizedBox(
                      width: panelWidth,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxPanelHeight),
                        child: Material(
                          color: Colors.white,
                          clipBehavior: Clip.antiAlias,
                          borderRadius: isTablet
                              ? BorderRadius.circular(26)
                              : const BorderRadius.vertical(top: Radius.circular(26)),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(22, 21, 22, 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Create a note',
                                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _closeComposer,
                                      tooltip: 'Close',
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _titleController,
                                  autofocus: false,
                                  textCapitalization: TextCapitalization.sentences,
                                  decoration: InputDecoration(
                                    labelText: 'Title (optional)',
                                    border: const OutlineInputBorder(),
                                    errorText: _errorText,
                                  ),
                                  onChanged: (_) {
                                    if (_errorText != null) setState(() => _errorText = null);
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _contentController,
                                  autofocus: false,
                                  minLines: 5,
                                  maxLines: 9,
                                  textCapitalization: TextCapitalization.sentences,
                                  decoration: const InputDecoration(
                                    labelText: 'Write your note',
                                    alignLabelWithHint: true,
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (_) {
                                    if (_errorText != null) setState(() => _errorText = null);
                                  },
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _closeComposer,
                                        child: const Text('Cancel'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: _saveNote,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          padding: const EdgeInsets.all(13),
                                        ),
                                        icon: const Icon(Icons.check_rounded, size: 18),
                                        label: const Text('Save note'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.dateLabel, required this.onDelete});

  final NoteItem note;
  final String dateLabel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(17, 14, 8, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          boxShadow: [
            BoxShadow(color: AppColors.ink.withValues(alpha: .035), blurRadius: 16, offset: const Offset(0, 5)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: AppColors.softPurple, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.sticky_note_2_outlined, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(note.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink)),
                    if (note.content.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(note.content, maxLines: 5, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.muted)),
                    ],
                    const SizedBox(height: 8),
                    Text(dateLabel, style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'Delete note',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFB7AFC8), size: 20),
            ),
          ],
        ),
      );
}

class _EmptyNotesState extends StatelessWidget {
  const _EmptyNotesState();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(26)),
                child: const Icon(Icons.description_rounded, color: AppColors.primary, size: 44),
              ),
              const SizedBox(height: 20),
              const Text('No notes yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ink)),
              const SizedBox(height: 8),
              const Text('Tap the + button below to save ideas, reminders and quick thoughts.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 13)),
            ],
          ),
        ),
      );
}
