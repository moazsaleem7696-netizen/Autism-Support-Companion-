import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/app_models.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/icon_mapper.dart';
import '../../../core/widgets/stitch_components.dart';

/// Screen 15: Today's Visual Routine (UC-06 Task Management)
class TodayVisualRoutineScreen extends StatelessWidget {
  final bool showBackButton;

  const TodayVisualRoutineScreen({super.key, this.showBackButton = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final routine = state.routine;
    final tasks = routine.tasks;
    final currentIndex = tasks.indexWhere((t) => !t.isCompleted);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        title: Text(routine.title),
        actions: [
          IconButton(
            tooltip: 'Reset today',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => state.resetDailyRoutineProgress(),
          ),
          IconButton(
            tooltip: 'Edit routine (Caregiver)',
            icon: const Icon(Icons.edit_calendar_rounded),
            onPressed: () async {
              final ok = state.portal == UserPortal.caregiver ||
                  await showCaregiverPinDialog(context);
              if (ok && context.mounted) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const RoutineBuilderScreen(),
                  ),
                );
              }
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Today's Schedule", style: textTheme.headlineMedium),
                  const SizedBox(height: 14),
                  ...List.generate(tasks.length, (i) {
                    final task = tasks[i];
                    final isCurrent = i == currentIndex;
                    if (isCurrent) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: StitchCard(
                          color: AppColors.primaryContainer,
                          borderColor: AppColors.lightPrimary,
                          borderWidth: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: AppColors.paperWhite,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      IconMapper.fromName(task.iconName),
                                      color: AppColors.lightPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            SensoryBadge(
                                              icon: Icons.play_arrow_rounded,
                                              label: 'NOW • ${task.durationMinutes} min',
                                              backgroundColor: AppColors.paperWhite,
                                              foregroundColor: AppColors.lightPrimary,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          task.title,
                                          style: textTheme.titleLarge?.copyWith(
                                            color: AppColors.onPrimaryContainer,
                                          ),
                                        ),
                                        Text(
                                          'Scheduled: ${task.scheduledTime}',
                                          style: textTheme.labelMedium?.copyWith(
                                            color: AppColors.onPrimaryContainer,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () async {
                                        await state.completeTask(task.id);
                                        if (!context.mounted) return;
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => PositiveReinforcementScreen(
                                              taskTitle: task.title,
                                              starsEarned: task.rewardStars,
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.done_all_rounded),
                                      label: const Text('Mark Done'),
                                    ),
                                  ),
                                  if (task.steps.isNotEmpty) ...[
                                    const SizedBox(width: 10),
                                    OutlinedButton(
                                      onPressed: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => StepByStepTaskScreen(task: task),
                                        ),
                                      ),
                                      child: const Text('Step Guide'),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StitchCard(
                        onTap: task.steps.isEmpty
                            ? null
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => StepByStepTaskScreen(task: task),
                                  ),
                                ),
                        color: task.isCompleted
                            ? AppColors.calmGreenContainer
                            : AppColors.paperWhite,
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                IconMapper.fromName(task.iconName),
                                color: AppColors.lightPrimary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(task.title, style: textTheme.titleMedium),
                                  Text(
                                    task.isCompleted
                                        ? 'Completed ${task.completedAt != null ? DateFormat.jm().format(task.completedAt!) : ""}'
                                        : (task.steps.isNotEmpty
                                            ? 'Up next • ${task.steps.length} step guide'
                                            : 'Upcoming • ${task.scheduledTime}'),
                                    style: textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              task.isCompleted
                                  ? Icons.check_circle_rounded
                                  : (task.steps.isNotEmpty
                                      ? Icons.chevron_right_rounded
                                      : Icons.schedule_rounded),
                              color: task.isCompleted
                                  ? AppColors.calmGreen
                                  : AppColors.dustySlate,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 16: Step-by-Step Task Breakdown
class StepByStepTaskScreen extends StatefulWidget {
  final RoutineTask task;

  const StepByStepTaskScreen({super.key, required this.task});

  @override
  State<StepByStepTaskScreen> createState() => _StepByStepTaskScreenState();
}

class _StepByStepTaskScreenState extends State<StepByStepTaskScreen> {
  int _stepIndex = 0;

  @override
  Widget build(BuildContext context) {
    final steps = widget.task.steps.isEmpty
        ? [
            TaskStep(
              title: widget.task.title,
              instruction: 'Complete ${widget.task.title} calmly at your own pace.',
              shortAction: 'Done',
            ),
          ]
        : widget.task.steps;
    final step = steps[_stepIndex];
    final isLast = _stepIndex == steps.length - 1;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task.title),
        actions: [
          IconButton(
            tooltip: 'Read step aloud',
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () =>
                TtsService.instance.speak('${step.title}. ${step.instruction}'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Step ${_stepIndex + 1} of ${steps.length}',
                    style: textTheme.labelLarge?.copyWith(color: AppColors.lightPrimary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (_stepIndex + 1) / steps.length,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(999),
                    backgroundColor: AppColors.surfaceContainerHigh,
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: StitchCard(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (step.imageAsset != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                step.imageAsset!,
                                height: 210,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Icon(
                                  IconMapper.fromName(widget.task.iconName),
                                  size: 84,
                                  color: AppColors.lightPrimary,
                                ),
                              ),
                            )
                          else
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                IconMapper.fromName(widget.task.iconName),
                                size: 58,
                                color: AppColors.lightPrimary,
                              ),
                            ),
                          const SizedBox(height: 20),
                          Text(
                            step.title,
                            style: textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            step.instruction,
                            style: textTheme.bodyLarge?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _stepIndex > 0
                              ? () => setState(() => _stepIndex--)
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: Text(_stepIndex > 0 ? 'Previous' : 'Schedule'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () async {
                            if (!isLast) {
                              setState(() => _stepIndex++);
                            } else {
                              await context.read<AppState>().completeTask(widget.task.id);
                              if (!context.mounted) return;
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => PositiveReinforcementScreen(
                                    taskTitle: widget.task.title,
                                    starsEarned: widget.task.rewardStars,
                                  ),
                                ),
                              );
                            }
                          },
                          icon: Icon(isLast ? Icons.check_circle_rounded : Icons.arrow_forward_rounded),
                          label: Text(isLast ? 'Finish' : 'Next Step'),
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
    );
  }
}

/// Screen 17: Caregiver Routine Builder
class RoutineBuilderScreen extends StatefulWidget {
  const RoutineBuilderScreen({super.key});

  @override
  State<RoutineBuilderScreen> createState() => _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends State<RoutineBuilderScreen> {
  late TextEditingController _titleCtrl;
  late List<String> _days;
  late String _alertMode;
  late List<RoutineTask> _tasks;

  static const _dayLabels = [
    ('M', 'M'),
    ('T', 'T'),
    ('W', 'W'),
    ('T2', 'T'),
    ('F', 'F'),
    ('S', 'S'),
    ('S2', 'S'),
  ];

  @override
  void initState() {
    super.initState();
    final routine = context.read<AppState>().routine;
    _titleCtrl = TextEditingController(text: routine.title);
    _days = List.of(routine.daysOfWeek);
    _alertMode = routine.alertMode;
    _tasks = List.of(routine.tasks);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _addNewTask() async {
    final nameCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '09:30 AM');
    final durCtrl = TextEditingController(text: '5');

    final created = await showDialog<RoutineTask>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Routine Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Task Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: timeCtrl,
              decoration: const InputDecoration(labelText: 'Scheduled Time'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: durCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Duration (minutes)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.of(ctx).pop(
                RoutineTask(
                  id: const Uuid().v4(),
                  title: nameCtrl.text.trim(),
                  iconName: 'task_alt',
                  durationMinutes: int.tryParse(durCtrl.text) ?? 5,
                  scheduledTime: timeCtrl.text.trim(),
                ),
              );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    timeCtrl.dispose();
    durCtrl.dispose();

    if (created != null && mounted) {
      setState(() => _tasks.add(created));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Routine Builder')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Caregiver schedule editor', style: textTheme.bodyMedium),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Routine Title'),
                  ),
                  const SizedBox(height: 16),
                  Text('Days of Week', style: textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _dayLabels.map((d) {
                      final active = _days.contains(d.$1);
                      return InkWell(
                        onTap: () => setState(() {
                          if (active) {
                            _days.remove(d.$1);
                          } else {
                            _days.add(d.$1);
                          }
                        }),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? AppColors.lightPrimary : AppColors.paperWhite,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          child: Text(
                            d.$2,
                            style: textTheme.labelLarge?.copyWith(
                              color: active ? AppColors.onPrimary : AppColors.charcoalSlate,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Task Steps', style: textTheme.labelLarge),
                      FilledButton.tonalIcon(
                        onPressed: _addNewTask,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add Task'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(_tasks.length, (i) {
                    final task = _tasks[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: StitchCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.drag_indicator_rounded, color: AppColors.dustySlate),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${i + 1}. ${task.title}', style: textTheme.titleMedium),
                                  Text(
                                    '${task.durationMinutes}m • ${task.scheduledTime}',
                                    style: textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Reminder',
                              onPressed: () {
                                setState(() {
                                  _tasks[i] = task.copyWith(
                                    reminderEnabled: !task.reminderEnabled,
                                  );
                                });
                              },
                              icon: Icon(
                                task.reminderEnabled
                                    ? Icons.notifications_active_rounded
                                    : Icons.notifications_off_outlined,
                                color: AppColors.lightPrimary,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove task',
                              onPressed: () => setState(() => _tasks.removeAt(i)),
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 14),
                  Text('Alert Chime', style: textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Gentle chime')),
                          selected: _alertMode == 'gentle_chime',
                          onSelected: (_) => setState(() => _alertMode = 'gentle_chime'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Haptic only')),
                          selected: _alertMode == 'haptic_only',
                          onSelected: (_) => setState(() => _alertMode = 'haptic_only'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () async {
                      final state = context.read<AppState>();
                      await state.saveRoutine(
                        state.routine.copyWith(
                          title: _titleCtrl.text.trim().isEmpty
                              ? 'Morning Routine'
                              : _titleCtrl.text.trim(),
                          daysOfWeek: _days,
                          alertMode: _alertMode,
                          tasks: _tasks,
                        ),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Routine published')),
                      );
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.publish_rounded),
                    label: const Text('Publish Routine'),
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

/// Screen 18: Positive Reinforcement Celebration
class PositiveReinforcementScreen extends StatelessWidget {
  final String taskTitle;
  final int starsEarned;

  const PositiveReinforcementScreen({
    super.key,
    required this.taskTitle,
    this.starsEarned = 3,
  });

  @override
  Widget build(BuildContext context) {
    final totalStars = context.select<AppState, int>((s) => s.activeChild.rewardStars);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (_) => const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.star_rounded,
                          size: 46,
                          color: AppColors.energeticYellow,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.energeticYellowContainer,
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 64,
                          color: AppColors.onEnergeticYellowContainer,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Great Job!',
                          style: textTheme.displaySmall?.copyWith(
                            color: AppColors.onEnergeticYellowContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You finished "$taskTitle" calmly.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 14),
                        SensoryBadge(
                          icon: Icons.stars_rounded,
                          label: 'You earned $starsEarned Stars! (Total: $totalStars)',
                          backgroundColor: AppColors.paperWhite,
                          foregroundColor: AppColors.onEnergeticYellowContainer,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('Return to Home'),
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
