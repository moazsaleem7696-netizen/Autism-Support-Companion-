import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stitch_components.dart';
import '../../aac/presentation/aac_screens.dart';
import '../../calm/presentation/calm_screens.dart';
import '../../profile/presentation/profile_and_settings_screens.dart';
import '../../routine/presentation/routine_screens.dart';
import '../../social/presentation/social_and_learning_screens.dart';

/// Child Portal Shell with persistent 5-tab navigation (Home, Schedule, AAC Talk, Calm, Profile)
class ChildPortalShell extends StatefulWidget {
  const ChildPortalShell({super.key});

  @override
  State<ChildPortalShell> createState() => _ChildPortalShellState();
}

class _ChildPortalShellState extends State<ChildPortalShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ChildHomeDashboard(onSwitchTab: (idx) => setState(() => _tabIndex = idx)),
      const TodayVisualRoutineScreen(),
      const MainAacBoardScreen(),
      const CalmCornerHubScreen(),
      UserProfileNeedsScreen(onOpenAac: () => setState(() => _tabIndex = 2)),
    ];

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: pages),
      bottomNavigationBar: ChildBottomNavBar(
        currentIndex: _tabIndex,
        onTap: (idx) => setState(() => _tabIndex = idx),
      ),
    );
  }
}

/// Screen 9: Child Home Dashboard
class ChildHomeDashboard extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;

  const ChildHomeDashboard({super.key, required this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    final tasks = state.routine.tasks;
    final doneCount = tasks.where((t) => t.isCompleted).length;
    final mood = state.latestMood;
    final moodStyle = MoodStyle.of(mood);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ChildAvatarView(
                      avatarKey: child.avatarKey,
                      avatarPath: child.avatarPath,
                      size: 56,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('h:mm a').format(DateTime.now()),
                            style: textTheme.labelMedium,
                          ),
                          Text('Hi, ${child.name}!', style: textTheme.headlineMedium),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const VisualMoodCheckInScreen(),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(999),
                      child: SensoryBadge(
                        icon: mood.icon,
                        label: mood.title.split('/').first.trim(),
                        backgroundColor: moodStyle.container,
                        foregroundColor: moodStyle.onContainer,
                      ),
                    ),
                  ],
                ),
                if (state.nextUpcomingReminderTask != null) ...[
                  const SizedBox(height: 14),
                  StitchCard(
                    color: AppColors.primaryContainer,
                    onTap: () => onSwitchTab(1),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_rounded,
                          color: AppColors.lightPrimary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Up Next Reminder', style: textTheme.labelMedium),
                              Text(
                                '${state.nextUpcomingReminderTask!.title} • ${state.nextUpcomingReminderTask!.scheduledTime}',
                                style: textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                  children: [
                    _HomeActionCard(
                      icon: Icons.calendar_today_rounded,
                      title: 'My Routine',
                      subtitle: '$doneCount of ${tasks.length} done',
                      container: AppColors.primaryContainer,
                      onContainer: AppColors.onPrimaryContainer,
                      onTap: () => onSwitchTab(1),
                    ),
                    _HomeActionCard(
                      icon: Icons.chat_bubble_rounded,
                      title: 'Talk to Me',
                      subtitle: 'AAC Board',
                      container: AppColors.calmGreenContainer,
                      onContainer: AppColors.onCalmGreenContainer,
                      onTap: () => onSwitchTab(2),
                    ),
                    _HomeActionCard(
                      icon: Icons.spa_rounded,
                      title: 'Calm Corner',
                      subtitle: 'Breathe & rest',
                      container: AppColors.sadBlueContainer,
                      onContainer: AppColors.onSadBlueContainer,
                      onTap: () => onSwitchTab(3),
                    ),
                    _HomeActionCard(
                      icon: Icons.extension_rounded,
                      title: 'Play & Learn',
                      subtitle: 'Social stories',
                      container: AppColors.energeticYellowContainer,
                      onContainer: AppColors.onEnergeticYellowContainer,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SocialSkillsLibraryScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                StitchCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const VisualMoodCheckInScreen(),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.mood_rounded, size: 28, color: AppColors.lightPrimary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'How does your body feel?',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                StitchCard(
                  color: AppColors.overwhelmedOrangeContainer,
                  borderColor: AppColors.overwhelmedOrange,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CopingStrategyCardScreen(),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.support_rounded,
                        size: 28,
                        color: AppColors.onOverwhelmedOrangeContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'I Need a Calm Break / Help',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.onOverwhelmedOrangeContainer,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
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

class _HomeActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color container;
  final Color onContainer;
  final VoidCallback onTap;

  const _HomeActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.container,
    required this.onContainer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return StitchCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: container,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: onContainer, size: 26),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              Text(subtitle, style: textTheme.labelMedium),
            ],
          ),
        ],
      ),
    );
  }
}
