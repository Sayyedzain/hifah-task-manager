import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/task_filter.dart';
import '../models/task_item.dart';
import '../providers/task_provider.dart';
import '../widgets/app_background.dart';
import '../widgets/task_card.dart';
import '../widgets/task_delete_dialog.dart';
import '../widgets/notification_bell_button.dart';
import '../widgets/app_back_button.dart';

const _monthNames = <String>[
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _monthAbbreviations = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _weekdayNames = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class TodayTasksScreen extends StatelessWidget {
  const TodayTasksScreen({super.key, required this.onBack, required this.onOpenNotifications});
  final VoidCallback onBack;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    // Select only the values displayed by this page. Other provider changes do
    // not force this screen to rebuild unnecessarily.
    final selectedDate = context.select<TaskProvider, DateTime>((provider) => provider.selectedDate);
    final selectedFilter = context.select<TaskProvider, TaskFilter>((provider) => provider.filter);
    final visibleTasks = context.select<TaskProvider, List<TaskItem>>((provider) => provider.filteredTasks);
    final isToday = _isSameDate(selectedDate, DateTime.now());

    return AppBackground(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Row(
              children: [
                AppBackButton(onPressed: onBack, tooltip: 'Go to previous screen'),
                Expanded(
                  child: Text(
                    isToday ? 'Today’s Tasks' : 'Tasks',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ink),
                  ),
                ),
                NotificationBellButton(onPressed: onOpenNotifications),
              ],
            ),
          ),
          _CalendarMonthHeader(selectedDate: selectedDate),
          _CalendarDateStrip(selectedDate: selectedDate),
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
              children: TaskFilter.values
                  .map((filter) => _FilterChip(filter: filter, selected: selectedFilter == filter))
                  .toList(growable: false),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              reverseDuration: const Duration(milliseconds: 170),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0, .025), end: Offset.zero).animate(animation),
                  child: child,
                ),
              ),
              child: visibleTasks.isEmpty
                  ? _EmptyTasksState(
                      key: ValueKey('empty-${_dateKey(selectedDate)}-${selectedFilter.name}'),
                      selectedDate: selectedDate,
                    )
                  : ListView.builder(
                      key: ValueKey('tasks-${_dateKey(selectedDate)}-${selectedFilter.name}'),
                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                      itemCount: visibleTasks.length,
                      itemBuilder: (context, index) {
                        final task = visibleTasks[index];
                        return TaskCard(
                          key: ValueKey(task.id),
                          task: task,
                          onStatusTap: () => context.read<TaskProvider>().cycleStatus(task.id),
                          onDelete: () => confirmDeleteTask(context, task),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarMonthHeader extends StatelessWidget {
  const _CalendarMonthHeader({required this.selectedDate});
  final DateTime selectedDate;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(21, 3, 18, 2),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 19),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${_monthNames[selectedDate.month - 1]} ${selectedDate.year}',
                style: const TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              onPressed: () => context.read<TaskProvider>().selectDate(DateTime.now()),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary, visualDensity: VisualDensity.compact),
              child: const Text('Today'),
            ),
            IconButton(
              tooltip: 'Previous month',
              visualDensity: VisualDensity.compact,
              onPressed: () => context.read<TaskProvider>().moveSelectedMonth(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: 'Next month',
              visualDensity: VisualDensity.compact,
              onPressed: () => context.read<TaskProvider>().moveSelectedMonth(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      );
}

class _CalendarDateStrip extends StatelessWidget {
  const _CalendarDateStrip({required this.selectedDate});
  final DateTime selectedDate;

  @override
  Widget build(BuildContext context) {
    final start = selectedDate.subtract(const Duration(days: 3));
    return SizedBox(
      height: 99,
      child: ListView.builder(
        key: ValueKey('date-strip-${_dateKey(selectedDate)}'),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(17, 7, 17, 8),
        itemCount: 7,
        itemBuilder: (context, index) {
          final date = start.add(Duration(days: index));
          return _DateTile(date: date, selected: _isSameDate(date, selectedDate));
        },
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({required this.date, required this.selected});
  final DateTime date;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final hasTasks = context.select<TaskProvider, bool>((provider) => provider.hasTasksOnDate(date));
    return Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => context.read<TaskProvider>().selectDate(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 68,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: selected
                    ? [BoxShadow(color: AppColors.primary.withValues(alpha: .2), blurRadius: 12, offset: const Offset(0, 6))]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: TextStyle(fontSize: 10, color: selected ? Colors.white.withValues(alpha: .85) : AppColors.muted),
                    child: Text(_monthAbbreviations[date.month - 1]),
                  ),
                  const SizedBox(height: 5),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: selected ? Colors.white : AppColors.ink),
                    child: Text('${date.day}'),
                  ),
                  const SizedBox(height: 4),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: TextStyle(fontSize: 10, color: selected ? Colors.white : AppColors.muted),
                    child: Text(_weekdayNames[date.weekday - 1]),
                  ),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: hasTasks ? 5 : 3,
                    height: hasTasks ? 5 : 3,
                    decoration: BoxDecoration(
                      color: hasTasks
                          ? (selected ? Colors.white : AppColors.primary)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.filter, required this.selected});
  final TaskFilter filter;
  final bool selected;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 9),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: () => context.read<TaskProvider>().setFilter(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.softPurple,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  child: Text(filter.label),
                ),
              ),
            ),
          ),
        ),
      );
}

class _EmptyTasksState extends StatelessWidget {
  const _EmptyTasksState({super.key, required this.selectedDate});
  final DateTime selectedDate;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(color: AppColors.softPurple, borderRadius: BorderRadius.circular(22)),
                child: const Icon(Icons.event_available_rounded, color: AppColors.primary, size: 32),
              ),
              const SizedBox(height: 15),
              const Text('No tasks scheduled', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.ink)),
              const SizedBox(height: 6),
              Text(
                'There are no tasks for ${_monthNames[selectedDate.month - 1]} ${selectedDate.day}. Select another date or add a task.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, height: 1.45, color: AppColors.muted),
              ),
            ],
          ),
        ),
      );
}

bool _isSameDate(DateTime first, DateTime second) =>
    first.year == second.year && first.month == second.month && first.day == second.day;

String _dateKey(DateTime date) => '${date.year}-${date.month}-${date.day}';
