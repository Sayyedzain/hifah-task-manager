import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/app_notification.dart';
import '../models/task_group.dart';
import '../providers/task_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/add_task_panel.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/notification_center_panel.dart';
import '../widgets/reminder_popup.dart';
import 'home_screen.dart';
import 'notes_screen.dart';
import 'profile_screen.dart';
import 'today_tasks_screen.dart';
import 'welcome_screen.dart';

/// Root navigation shell.
///
/// IndexedStack keeps each tab mounted. The add-task form is also kept in the
/// root tree and hidden with Offstage, avoiding a separate modal route and its
/// FocusScope teardown when a task is cancelled or submitted.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with SingleTickerProviderStateMixin {
  int _selectedTab = 0;
  final GlobalKey<NotesScreenState> _notesScreenKey = GlobalKey<NotesScreenState>();
  final List<int> _tabHistory = <int>[];
  bool _hasStarted = false;
  bool _showAddTaskPanel = false;
  bool _showNotificationCenter = false;
  AppNotification? _activeReminder;
  Timer? _reminderCheckTimer;
  Timer? _reminderPopupTimer;
  late final AnimationController _tabTransitionController;
  late final Animation<double> _tabFade;
  late final Animation<Offset> _tabSlide;

  @override
  void initState() {
    super.initState();
    _tabTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 190),
      value: 1,
    );
    final curve = CurvedAnimation(
      parent: _tabTransitionController,
      curve: Curves.easeOutCubic,
    );
    _tabFade = curve;
    _tabSlide = Tween<Offset>(
      begin: const Offset(.025, 0),
      end: Offset.zero,
    ).animate(curve);
    _reminderCheckTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkTaskReminders(),
    );
  }

  void _openTab(int index) {
    if (!mounted || index == _selectedTab || index < 0 || index > 3) return;
    _tabHistory.add(_selectedTab);
    _changeTab(index);
  }

  void _goBackToPreviousTab() {
    if (!mounted) return;
    if (_tabHistory.isNotEmpty) {
      final previousTab = _tabHistory.removeLast();
      _changeTab(previousTab);
    } else if (_selectedTab != 0) {
      // Home is the safe fallback when a screen is opened directly.
      _changeTab(0);
    }
  }

  void _changeTab(int index) {
    if (!mounted || index == _selectedTab) return;
    setState(() => _selectedTab = index);
    _tabTransitionController.forward(from: 0);
  }

  void _startApp() {
    if (!mounted) return;
    setState(() => _hasStarted = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkTaskReminders());
  }

  void _openNotificationCenter() {
    if (!mounted) return;
    _reminderPopupTimer?.cancel();
    setState(() {
      _showNotificationCenter = true;
      _activeReminder = null;
    });
  }

  void _closeNotificationCenter() {
    if (!mounted || !_showNotificationCenter) return;
    setState(() => _showNotificationCenter = false);
  }

  void _dismissReminder() {
    _reminderPopupTimer?.cancel();
    if (mounted) setState(() => _activeReminder = null);
  }

  void _checkTaskReminders() {
    if (!mounted || !_hasStarted) return;
    if (!context.read<ProfileProvider>().notificationsEnabled) return;

    final tasks = context.read<TaskProvider>().tasks;
    final created = context.read<NotificationProvider>().checkTaskDeadlines(tasks);
    if (created.isEmpty || _showNotificationCenter) return;

    _reminderPopupTimer?.cancel();
    setState(() => _activeReminder = created.first);
    _reminderPopupTimer = Timer(const Duration(seconds: 9), () {
      if (mounted) setState(() => _activeReminder = null);
    });
  }

  void _onFloatingActionButtonPressed() {
    if (_selectedTab == 2) {
      _notesScreenKey.currentState?.openComposer();
      return;
    }
    _openAddTaskPanel();
  }

  void _openAddTaskPanel() {
    if (!mounted || _showAddTaskPanel) return;
    setState(() => _showAddTaskPanel = true);
  }

  void _closeAddTaskPanel() {
    if (!mounted || !_showAddTaskPanel) return;
    setState(() => _showAddTaskPanel = false);
  }

  void _createTask({
    required String title,
    required String project,
    required String group,
    required DateTime dueAt,
  }) {
    context.read<TaskProvider>().addTask(
      title: title,
      project: project,
      group: group,
      dueAt: dueAt,
    );
    _checkTaskReminders();
  }

  @override
  void dispose() {
    _reminderCheckTimer?.cancel();
    _reminderPopupTimer?.cancel();
    _tabTransitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasStarted) {
      return WelcomeScreen(onStart: _startApp);
    }

    final groups = context.select<TaskProvider, List<TaskGroup>>(
      (provider) => provider.groups,
    );
    final selectedDate = context.select<TaskProvider, DateTime>(
      (provider) => provider.selectedDate,
    );

    return PopScope<Object?>(
      canPop: !_showAddTaskPanel && !_showNotificationCenter && _tabHistory.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        // Handle Android/system back as an in-page dismiss while the task form
        // is visible. The current route remains mounted.
        if (!didPop && _showAddTaskPanel) {
          _closeAddTaskPanel();
        } else if (!didPop && _showNotificationCenter) {
          _closeNotificationCenter();
        } else if (!didPop && _tabHistory.isNotEmpty) {
          _goBackToPreviousTab();
        } else if (!didPop && _selectedTab != 0) {
          _goBackToPreviousTab();
        }
      },
      child: Stack(
        children: [
          Scaffold(
            body: SafeArea(
              child: FadeTransition(
                opacity: _tabFade,
                child: SlideTransition(
                  position: _tabSlide,
                  child: IndexedStack(
                    index: _selectedTab,
                    sizing: StackFit.expand,
                    children: [
                      HomeScreen(
                        onOpenTasks: () => _openTab(1),
                        onOpenNotifications: _openNotificationCenter,
                      ),
                      TodayTasksScreen(
                        onBack: _goBackToPreviousTab,
                        onOpenNotifications: _openNotificationCenter,
                      ),
                      NotesScreen(key: _notesScreenKey, onBack: _goBackToPreviousTab),
                      ProfileScreen(onBack: _goBackToPreviousTab),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: AppBottomNavigation(
              selectedIndex: _selectedTab,
              onSelect: _openTab,
              showFab: _selectedTab < 3,
            ),
            floatingActionButton: _selectedTab < 3
                ? Container(
                    width: 56,
                    height: 56,
                    // Material UI's FloatingActionButton does not expose a
                    // shadowColor parameter. Draw the purple shadow outside
                    // the button instead, keeping the button itself flat.
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x806035E8),
                          blurRadius: 20,
                          spreadRadius: 1,
                          offset: Offset(0, 7),
                        ),
                      ],
                    ),
                    child: FloatingActionButton(
                      onPressed: _onFloatingActionButtonPressed,
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      focusElevation: 0,
                      hoverElevation: 0,
                      highlightElevation: 0,
                      shape: const CircleBorder(),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  )
                : null,
            floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          ),
          Positioned.fill(
            child: Offstage(
              offstage: !_showAddTaskPanel,
              child: AddTaskPanel(
                groups: groups,
                initialDate: selectedDate,
                isVisible: _showAddTaskPanel,
                onCreateTask: _createTask,
                onCancel: _closeAddTaskPanel,
              ),
            ),
          ),
          Positioned.fill(
            child: Offstage(
              offstage: !_showNotificationCenter,
              child: NotificationCenterPanel(onClose: _closeNotificationCenter),
            ),
          ),
          if (_activeReminder != null && !_showNotificationCenter)
            Positioned(
              left: 0,
              right: 0,
              top: MediaQuery.of(context).padding.top + 12,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth >= AppDimensions.tabletBreakpoint
                      ? math.min(AppDimensions.reminderPopupMaxWidth, constraints.maxWidth - (AppDimensions.tabletPopupInset * 2))
                      : constraints.maxWidth - 28;
                  return Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: width,
                      child: ReminderPopup(
                        notification: _activeReminder!,
                        onOpenNotifications: _openNotificationCenter,
                        onDismiss: _dismissReminder,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
