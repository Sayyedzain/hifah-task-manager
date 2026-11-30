import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/project_progress_summary.dart';
import '../models/task_group.dart';
import '../providers/profile_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/add_task_group_panel.dart';
import '../widgets/app_background.dart';
import '../widgets/home_summary_card.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/project_details_sheet.dart';
import '../widgets/responsive_details_dialog.dart';
import '../widgets/project_progress_card.dart';
import '../widgets/section_heading.dart';
import '../widgets/task_group_tasks_sheet.dart';
import '../widgets/task_group_tile.dart';
import '../widgets/notification_bell_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTasks, required this.onOpenNotifications});

  final VoidCallback onOpenTasks;
  final VoidCallback onOpenNotifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showAddGroupPanel = false;

  void _showProjectDetails() {
    if (MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint) {
      showResponsiveDetailsDialog<void>(
        context: context,
        maxWidth: AppDimensions.detailsPopupMaxWidth,
        maxHeight: 820,
        builder: (_) => const ProjectDetailsSheet(dialogMode: true),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProjectDetailsSheet(),
    );
  }

  void _openAddGroupPanel() {
    if (_showAddGroupPanel) return;
    setState(() => _showAddGroupPanel = true);
  }

  void _closeAddGroupPanel() {
    if (!mounted || !_showAddGroupPanel) return;
    setState(() => _showAddGroupPanel = false);
  }

  bool _createGroup(String title) {
    final created = context.read<TaskProvider>().addGroup(title);
    if (created && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('“$title” group created.')),
      );
    }
    return created;
  }

  @override
  Widget build(BuildContext context) {
    final displayName = context.select<ProfileProvider, String>((provider) => provider.displayName);
    final groups = context.select<TaskProvider, List<TaskGroup>>((provider) => provider.groups);
    final todayProgress = context.select<TaskProvider, double>((provider) => provider.progressForDate(DateTime.now()));
    final projectSummaries = context.select<TaskProvider, List<ProjectProgressSummary>>((provider) => provider.projectProgressSummaries);
    final activeCount = context.select<TaskProvider, int>((provider) => provider.activeCount);

    return Stack(
      children: [
        AppBackground(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 110),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(children: [
                      const ProfileAvatar(),
                      const SizedBox(width: 13),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Hello!', style: TextStyle(fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(displayName, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: AppColors.ink)),
                      ])),
                      NotificationBellButton(onPressed: widget.onOpenNotifications),
                    ]),
                    const SizedBox(height: 23),
                    HomeSummaryCard(onViewTasks: widget.onOpenTasks, onMore: _showProjectDetails, progress: todayProgress),
                    const SizedBox(height: 28),
                    SectionHeading(title: 'In Progress', count: '$activeCount'),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 151,
                      child: projectSummaries.isEmpty
                          ? const Center(
                              child: Text('Create a task to see project progress here.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final cardWidth = (constraints.maxWidth * .78).clamp(230.0, 315.0).toDouble();
                                return ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: projectSummaries.length,
                                  itemBuilder: (context, index) => ProjectProgressCard(
                                    key: ValueKey('project-${projectSummaries[index].project}'),
                                    summary: projectSummaries[index],
                                    width: cardWidth,
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 27),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final addGroupButton = TextButton.icon(
                          onPressed: _openAddGroupPanel,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add group'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            visualDensity: VisualDensity.compact,
                          ),
                        );

                        // On compact phones, give the title/count and action
                        // separate rows instead of forcing them into a narrow
                        // Expanded slot. Tablets keep the single-row layout.
                        if (constraints.maxWidth < 400) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SectionHeading(title: 'Task Groups', count: '${groups.length}'),
                              Align(
                                alignment: Alignment.centerRight,
                                child: addGroupButton,
                              ),
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(
                              child: SectionHeading(title: 'Task Groups', count: '${groups.length}'),
                            ),
                            addGroupButton,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 15),
                    ...groups.map((group) => TaskGroupTile(
                          key: ValueKey(group.title),
                          group: group,
                          onTap: () => showTaskGroupTasksSheet(context, group),
                        )),
                  ]),
                ),
              ),
            ],
          ),
        ),
        // Keep the form's text-field/focus subtree mounted for HomeScreen's lifetime.
        // Offstage hides it without tearing that subtree down on every close.
        Positioned.fill(
          child: Offstage(
            offstage: !_showAddGroupPanel,
            child: AddTaskGroupPanel(
              onCreateGroup: _createGroup,
              onCancel: _closeAddGroupPanel,
            ),
          ),
        ),
      ],
    );
  }
}
