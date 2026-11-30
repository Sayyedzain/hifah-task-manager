import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/profile_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/app_background.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/app_back_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  Future<void> _editProfile(BuildContext context, String currentName) async {
    final controller = TextEditingController(text: currentName);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Display name', hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              context.read<ProfileProvider>().updateDisplayName(controller.text);
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Task Management & To-Do List'),
        content: const Text('Organize your projects, manage daily tasks and track your progress in one place.'),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = context.select<ProfileProvider, String>((provider) => provider.displayName);
    final notificationsEnabled = context.select<ProfileProvider, bool>((provider) => provider.notificationsEnabled);
    final totalTasks = context.select<TaskProvider, int>((provider) => provider.totalCount);
    final completedTasks = context.select<TaskProvider, int>((provider) => provider.completedCount);
    final activeTasks = context.select<TaskProvider, int>((provider) => provider.activeCount);
    return AppBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
        children: [
          Row(children: [
            if (onBack != null) ...[
              AppBackButton(onPressed: onBack!, tooltip: 'Go to previous screen'),
              const SizedBox(width: 12),
            ],
            const Expanded(child: Text('My Profile', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: AppColors.ink))),
            IconButton(tooltip: 'About this app', onPressed: () => _showAbout(context), icon: const Icon(Icons.info_outline_rounded, color: AppColors.ink)),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7048ED), Color(0xFF5930D8)]),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: .19), blurRadius: 22, offset: const Offset(0, 9))],
            ),
            child: Row(children: [
              const ProfileAvatar(size: 72, borderColor: Colors.white, borderWidth: 2),
              const SizedBox(width: 15),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(displayName, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text('Personal workspace', style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 12)),
              ])),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Edit profile',
                onPressed: () => _editProfile(context, displayName),
                style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .18), foregroundColor: Colors.white),
                icon: const Icon(Icons.edit_rounded, size: 19),
              ),
            ]),
          ),
          const SizedBox(height: 26),
          const _ProfileSectionTitle('Your Activity'),
          const SizedBox(height: 13),
          Row(children: [
            Expanded(child: _ProfileStat(value: '$totalTasks', label: 'Total tasks', color: const Color(0xFF2499E8), icon: Icons.checklist_rounded)),
            const SizedBox(width: 9),
            Expanded(child: _ProfileStat(value: '$completedTasks', label: 'Completed', color: AppColors.office, icon: Icons.check_circle_rounded)),
            const SizedBox(width: 9),
            Expanded(child: _ProfileStat(value: '$activeTasks', label: 'Active', color: AppColors.study, icon: Icons.timelapse_rounded)),
          ]),
          const SizedBox(height: 26),
          const _ProfileSectionTitle('Preferences'),
          const SizedBox(height: 13),
          _ProfileCard(child: Row(children: [
            const _LeadingIcon(icon: Icons.notifications_active_rounded, color: AppColors.personal),
            const SizedBox(width: 13),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Notifications', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink)),
              SizedBox(height: 3),
              Text('Receive task reminders', style: TextStyle(fontSize: 11, color: Color(0xFF888592))),
            ])),
            Switch.adaptive(value: notificationsEnabled, activeThumbColor: AppColors.primary, onChanged: context.read<ProfileProvider>().setNotificationsEnabled),
          ])),
          const SizedBox(height: 24),
          const _ProfileSectionTitle('Account'),
          const SizedBox(height: 13),
          _ProfileCard(child: Column(children: [
            _ProfileActionRow(icon: Icons.person_outline_rounded, color: AppColors.office, title: 'Edit profile', subtitle: 'Change your display name', onTap: () => _editProfile(context, displayName)),
            Divider(height: 1, color: AppColors.ink.withValues(alpha: .06)),
            _ProfileActionRow(icon: Icons.info_outline_rounded, color: const Color(0xFF2499E8), title: 'About this app', subtitle: 'App information', onTap: () => _showAbout(context)),
          ])),
          const SizedBox(height: 22),
          const Center(child: Text('Task Management & To-Do List  •  Version 1.0.0', style: TextStyle(fontSize: 10, color: Color(0xFF96929F)))),
        ],
      ),
    );
  }
}

class _ProfileSectionTitle extends StatelessWidget {
  const _ProfileSectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.ink));
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(21), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .035), blurRadius: 16, offset: const Offset(0, 5))]),
        child: child,
      );
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        width: 42, height: 42,
        decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: color, size: 20),
      );
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label, required this.color, required this.icon});
  final String value;
  final String label;
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(21), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .035), blurRadius: 16, offset: const Offset(0, 5))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ink)),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Color(0xFF888592))),
        ]),
      );
}

class _ProfileActionRow extends StatelessWidget {
  const _ProfileActionRow({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        // This Material sits directly above the ListTile, so ink and hover
        // effects paint over the card decoration instead of being hidden by
        // the ProfileCard's decorated Container.
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 3),
          leading: _LeadingIcon(icon: icon, color: color),
          title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 10, color: Color(0xFF888592))),
          trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFFAAA6B2)),
          onTap: onTap,
        ),
      );
}
