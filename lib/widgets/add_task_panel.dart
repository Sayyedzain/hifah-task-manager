import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/task_group.dart';

/// An in-tree task form kept mounted by AppShell while it is hidden.
///
/// Unlike a modal bottom-sheet route, this panel does not create or tear down
/// a separate FocusScope whenever the user opens or cancels task creation.
class AddTaskPanel extends StatefulWidget {
  const AddTaskPanel({
    super.key,
    required this.groups,
    required this.initialDate,
    required this.isVisible,
    required this.onCreateTask,
    required this.onCancel,
  });

  final List<TaskGroup> groups;
  final DateTime initialDate;
  final bool isVisible;
  final void Function({
    required String title,
    required String project,
    required String group,
    required DateTime dueAt,
  }) onCreateTask;
  final VoidCallback onCancel;

  @override
  State<AddTaskPanel> createState() => _AddTaskPanelState();
}

class _AddTaskPanelState extends State<AddTaskPanel> {
  late final TextEditingController _titleController;
  late final TextEditingController _projectController;
  late String _selectedGroup;
  late DateTime _dueDate;
  late TimeOfDay _dueTime;
  String? _titleError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _projectController = TextEditingController();
    _selectedGroup = _defaultGroup(widget.groups);
    _projectController.text = _selectedGroup;
    _dueDate = _dateOnly(widget.initialDate);
    _dueTime = TimeOfDay.fromDateTime(
      DateTime.now().add(const Duration(hours: 1)),
    );
  }

  @override
  void didUpdateWidget(covariant AddTaskPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isVisible && !widget.isVisible) {
      // System back is handled by AppShell's PopScope. Reset and release focus
      // here while the panel remains mounted in the same widget subtree.
      _releaseFocus();
      _resetForm();
    }
    if (oldWidget.initialDate != widget.initialDate) {
      _dueDate = _dateOnly(widget.initialDate);
    }
    final groupStillExists = widget.groups.any(
      (group) => group.title == _selectedGroup,
    );
    if (!groupStillExists && widget.groups.isNotEmpty) {
      _selectedGroup = _defaultGroup(widget.groups);
      if (_projectController.text.trim().isEmpty ||
          oldWidget.groups.every(
            (group) => group.title != _projectController.text,
          )) {
        _projectController.text = _selectedGroup;
      }
    }
  }

  String _defaultGroup(List<TaskGroup> groups) {
    if (groups.isEmpty) return '';
    return groups.any((group) => group.title == 'Personal Project')
        ? 'Personal Project'
        : groups.first.title;
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  String get _formattedDate =>
      '${_dueDate.day.toString().padLeft(2, '0')}/'
      '${_dueDate.month.toString().padLeft(2, '0')}/${_dueDate.year}';

  void _releaseFocus() {
    // The panel remains mounted while Offstage is enabled, so the FocusScope
    // is not deactivated as part of cancellation or successful submission.
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _resetForm() {
    _titleController.clear();
    _projectController.text = _selectedGroup;
    _titleError = null;
    _dueDate = _dateOnly(widget.initialDate);
    _dueTime = TimeOfDay.fromDateTime(
      DateTime.now().add(const Duration(hours: 1)),
    );
  }

  void _cancel() {
    _releaseFocus();
    // The parent keeps this State mounted and flips isVisible to false. The
    // resulting didUpdateWidget resets the draft without disposing focus.
    widget.onCancel();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Please enter a task title.');
      return;
    }
    if (widget.groups.isEmpty) {
      setState(() => _titleError = 'Create a task group first.');
      return;
    }

    final groupExists = widget.groups.any(
      (group) => group.title == _selectedGroup,
    );
    if (!groupExists) {
      setState(() => _titleError = 'Choose a valid task group.');
      return;
    }

    final project = _projectController.text.trim().isEmpty
        ? _selectedGroup
        : _projectController.text.trim();
    final dueAt = DateTime(
      _dueDate.year,
      _dueDate.month,
      _dueDate.day,
      _dueTime.hour,
      _dueTime.minute,
    );

    _releaseFocus();
    // The task provider may notify several dashboard selectors. The form is
    // still mounted in the same widget tree while that update is delivered.
    widget.onCreateTask(
      title: title,
      project: project,
      group: _selectedGroup,
      dueAt: dueAt,
    );
    // Closing the panel triggers didUpdateWidget, which resets the form while
    // its State and FocusScope remain mounted.
    widget.onCancel();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (!mounted || picked == null) return;
    setState(() => _dueDate = _dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
    );
    if (!mounted || picked == null) return;
    setState(() => _dueTime = picked);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _projectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;

    return Material(
      color: Colors.black.withValues(alpha: .36),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final isTablet = viewport.maxWidth >= AppDimensions.tabletBreakpoint;
            final horizontalInset = isTablet ? 48.0 : 0.0;
            final panelWidth = math.min(
              isTablet ? AppDimensions.popupMaxWidth : viewport.maxWidth,
              math.max(0.0, viewport.maxWidth - horizontalInset),
            );
            final usableHeight = math.max(
              280.0,
              viewport.maxHeight - (isTablet ? 48.0 : 12.0),
            );
            final panelMaxHeight = math.min(
              usableHeight * (isTablet ? .88 : .92),
              isTablet ? 760.0 : viewport.maxHeight,
            );

            return Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _cancel,
                    child: const SizedBox.expand(),
                  ),
                ),
                Align(
                  alignment: isTablet ? Alignment.center : Alignment.bottomCenter,
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: EdgeInsets.only(bottom: viewInsets.bottom),
                    child: SizedBox(
                      width: panelWidth,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: panelMaxHeight),
                        child: Material(
                          color: Colors.white,
                          clipBehavior: Clip.antiAlias,
                          borderRadius: isTablet
                              ? BorderRadius.circular(26)
                              : const BorderRadius.vertical(top: Radius.circular(26)),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Add a new task',
                                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Close',
                                      onPressed: _cancel,
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _titleController,
                                  autofocus: false,
                                  textCapitalization: TextCapitalization.sentences,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: 'Task title',
                                    border: const OutlineInputBorder(),
                                    errorText: _titleError,
                                  ),
                                  onChanged: (_) {
                                    if (_titleError != null) setState(() => _titleError = null);
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _projectController,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    labelText: 'Project name',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  initialValue: widget.groups.any((group) => group.title == _selectedGroup)
                                      ? _selectedGroup
                                      : null,
                                  decoration: const InputDecoration(
                                    labelText: 'Task group',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: widget.groups
                                      .map((group) => DropdownMenuItem<String>(
                                            value: group.title,
                                            child: Text(group.title),
                                          ))
                                      .toList(growable: false),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    final previousGroup = _selectedGroup;
                                    setState(() {
                                      _selectedGroup = value;
                                      if (_projectController.text.trim().isEmpty ||
                                          _projectController.text.trim() == previousGroup) {
                                        _projectController.text = value;
                                      }
                                    });
                                  },
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Deadline',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 9),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        icon: const Icon(Icons.calendar_month_rounded),
                                        label: Text(_formattedDate),
                                        onPressed: _pickDate,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        icon: const Icon(Icons.access_time_rounded),
                                        label: Text(_dueTime.format(context)),
                                        onPressed: _pickTime,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _cancel,
                                        child: const Text('Cancel'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          padding: const EdgeInsets.all(14),
                                        ),
                                        onPressed: _submit,
                                        child: const Text('Create task'),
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
