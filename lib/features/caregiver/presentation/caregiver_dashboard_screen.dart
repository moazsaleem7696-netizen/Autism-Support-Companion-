import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/models/app_models.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stitch_components.dart';
import '../../aac/presentation/aac_screens.dart';
import '../../calm/presentation/calm_screens.dart';
import '../../profile/presentation/profile_and_settings_screens.dart';
import '../../routine/presentation/routine_screens.dart';
import '../../social/presentation/social_and_learning_screens.dart';

/// Screen 10: Caregiver Monitoring Dashboard
class CaregiverDashboardScreen extends StatelessWidget {
  const CaregiverDashboardScreen({super.key});

  Future<void> _showChangePinDialog(BuildContext context) async {
    final pinCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Caregiver PIN'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'New 4–6 digit PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (pinCtrl.text.trim().length >= 4) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Save PIN'),
          ),
        ],
      ),
    );
    if (saved == true && context.mounted) {
      await context.read<AppState>().updateCaregiverPin(pinCtrl.text);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Caregiver PIN updated')),
        );
      }
    }
    pinCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    final tasks = state.routine.tasks;
    final doneCount = tasks.where((t) => t.isCompleted).length;
    final logs = state.moodLogs.take(3).toList();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text("${child.name}'s Day"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.tonalIcon(
              onPressed: () => state.enterPortal(UserPortal.child),
              icon: const Icon(Icons.child_care_rounded),
              label: const Text('Child View'),
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => state.logout(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ChildAvatarView(
                        avatarKey: child.avatarKey,
                        avatarPath: child.avatarPath,
                        size: 54,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Guardian Dashboard', style: textTheme.labelMedium),
                            Text(
                              'Welcome, ${state.caregiver.fullName}',
                              style: textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      SensoryBadge(
                        icon: state.isSupabaseConnected
                            ? Icons.cloud_done_rounded
                            : Icons.offline_pin_rounded,
                        label: state.isSupabaseConnected ? 'Synced' : 'Local Mode',
                      ),
                    ],
                  ),
                  if (state.isSupabaseConnected) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () async {
                          await state.hydrateFromSupabase();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Synced with Supabase cloud')),
                            );
                          }
                        },
                        icon: const Icon(Icons.sync_rounded, size: 18),
                        label: const Text('Sync Cloud Data'),
                      ),
                    ),
                  ],
                  if (state.caregiverHelpAlert != null) ...[
                    const SizedBox(height: 14),
                    StitchCard(
                      color: AppColors.overwhelmedOrangeContainer,
                      borderColor: AppColors.overwhelmedOrange,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.notifications_active_rounded,
                            color: AppColors.onOverwhelmedOrangeContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              state.caregiverHelpAlert!,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.onOverwhelmedOrangeContainer,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: state.dismissCaregiverAlert,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  StitchCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RoutineBuilderScreen()),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text("Today's Schedule Progress", style: textTheme.titleLarge),
                            ),
                            const SizedBox(width: 8),
                            SensoryBadge(
                              icon: Icons.check_circle_outline_rounded,
                              label: '$doneCount/${tasks.length}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$doneCount of ${tasks.length} routine tasks done',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: tasks.isEmpty ? 0 : doneCount / tasks.length,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(999),
                          backgroundColor: AppColors.surfaceContainerHigh,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Mood Log Timeline', style: textTheme.titleLarge),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CaregiverMoodIncidentLogScreen(),
                                ),
                              ),
                              child: const Text('Full Log'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...logs.map((entry) {
                          final style = MoodStyle.of(entry.mood);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 78,
                                  child: Text(
                                    DateFormat.jm().format(entry.createdAt),
                                    style: textTheme.labelMedium,
                                  ),
                                ),
                                Expanded(
                                  child: SensoryBadge(
                                    icon: entry.mood.icon,
                                    label: entry.mood.title,
                                    backgroundColor: style.container,
                                    foregroundColor: style.onContainer,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TodayVisualRoutineScreen(showBackButton: true),
                            ),
                          ),
                          icon: const Icon(Icons.bolt_rounded),
                          label: const Text('Routine View'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CopingStrategyCardScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.spa_rounded),
                          label: const Text('Calm Assist'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.55,
                    children: [
                      _ToolShortcut(
                        icon: Icons.add_photo_alternate_rounded,
                        label: 'Custom AAC Creator',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const CustomAacCreatorScreen()),
                        ),
                      ),
                      _ToolShortcut(
                        icon: Icons.tune_rounded,
                        label: 'Sensitivity Settings',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SensitivitySettingsScreen()),
                        ),
                      ),
                      _ToolShortcut(
                        icon: Icons.edit_calendar_rounded,
                        label: 'Routine Builder',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RoutineBuilderScreen()),
                        ),
                      ),
                      _ToolShortcut(
                        icon: Icons.accessibility_new_rounded,
                        label: 'Accessibility Controls',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AccessibilityControlsScreen()),
                        ),
                      ),
                      _ToolShortcut(
                        icon: Icons.menu_book_rounded,
                        label: 'Parents Guidance (EN/UR)',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ParentsGuidanceScreen()),
                        ),
                      ),
                      _ToolShortcut(
                        icon: Icons.help_outline_rounded,
                        label: 'Autism & AAC FAQ',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const FaqScreen()),
                        ),
                      ),
                      _ToolShortcut(
                        icon: Icons.pin_outlined,
                        label: 'Change Caregiver PIN',
                        onTap: () => _showChangePinDialog(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolShortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return StitchCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.lightPrimary, size: 26),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
