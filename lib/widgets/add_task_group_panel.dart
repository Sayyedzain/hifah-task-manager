import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';

/// An in-tree form for adding a task group.
///
/// HomeScreen keeps this widget mounted inside Offstage while hidden. This
/// avoids pushing and popping a route (and its FocusScope) just to collect a
/// short string. The text field and its internal focus state therefore remain
/// in one stable subtree for the lifetime of the Home tab.
class AddTaskGroupPanel extends StatefulWidget {
  const AddTaskGroupPanel({
    super.key,
    required this.onCreateGroup,
    required this.onCancel,
  });

  /// Returns false for a duplicate name; true when the group was created.
  final bool Function(String title) onCreateGroup;
  final VoidCallback onCancel;

  @override
  State<AddTaskGroupPanel> createState() => _AddTaskGroupPanelState();
}

class _AddTaskGroupPanelState extends State<AddTaskGroupPanel> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Enter a group name.');
      return;
    }

    // Clear keyboard focus before notifying Provider or hiding this panel.
    // The retained Offstage subtree keeps the text field mounted during close.
    FocusManager.instance.primaryFocus?.unfocus();
    final created = widget.onCreateGroup(title);
    if (!created) {
      setState(() => _errorText = 'A group with this name already exists.');
      return;
    }

    _controller.clear();
    setState(() => _errorText = null);
    widget.onCancel();
  }

  void _cancel() {
    FocusManager.instance.primaryFocus?.unfocus();
    _controller.clear();
    setState(() => _errorText = null);
    widget.onCancel();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: .34),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final viewInsets = MediaQuery.of(context).viewInsets;
            final isTablet = viewport.maxWidth >= AppDimensions.tabletBreakpoint;
            final panelWidth = math.min(
              isTablet ? 480.0 : viewport.maxWidth - 28,
              viewport.maxWidth - (isTablet ? 64.0 : 28.0),
            );
            final availableHeight = math.max(
              260.0,
              viewport.maxHeight - 24.0,
            );
            final panelMaxHeight = math.min(
              availableHeight * .88,
              isTablet ? 620.0 : viewport.maxHeight,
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
                Center(
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.only(bottom: viewInsets.bottom),
                    child: SizedBox(
                      width: panelWidth,
                      child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: panelMaxHeight),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {},
                        child: Material(
                          color: Colors.white,
                          clipBehavior: Clip.antiAlias,
                          borderRadius: BorderRadius.circular(24),
                          elevation: 12,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Create task group',
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                              color: AppColors.ink,
                                              fontWeight: FontWeight.w700,
                                            ),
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
                                  controller: _controller,
                                  autofocus: false,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.done,
                                  maxLength: 30,
                                  decoration: InputDecoration(
                                    labelText: 'Group name',
                                    hintText: 'e.g. Freelance Work',
                                    errorText: _errorText,
                                    counterText: '',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onChanged: (_) {
                                    if (_errorText != null) setState(() => _errorText = null);
                                  },
                                  onSubmitted: (_) => _submit(),
                                ),
                                const SizedBox(height: 22),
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
                                      child: FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                        ),
                                        onPressed: _submit,
                                        icon: const Icon(Icons.add_rounded, size: 18),
                                        label: const Text('Create group'),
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
              ),
              ],
            );
          },
        ),
      ),
    );
  }
}
