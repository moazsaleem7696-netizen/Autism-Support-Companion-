import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';

import '../../../core/data/default_seed_data.dart';
import '../../../core/models/app_models.dart';
import '../../../core/services/sound_service.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/icon_mapper.dart';
import '../../../core/widgets/stitch_components.dart';

/// Screen 19: Calm Corner Hub (UC-04 Sensory Support)
class CalmCornerHubScreen extends StatefulWidget {
  final bool showBackButton;

  const CalmCornerHubScreen({super.key, this.showBackButton = false});

  @override
  State<CalmCornerHubScreen> createState() => _CalmCornerHubScreenState();
}

class _CalmCornerHubScreenState extends State<CalmCornerHubScreen> {
  final List<bool> _popped = List.filled(5, false);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBackButton,
        title: const Text('Calm Corner'),
        actions: [
          IconButton(
            tooltip: 'Check mood',
            icon: const Icon(Icons.mood_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const VisualMoodCheckInScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Quiet Space', style: textTheme.labelLarge?.copyWith(color: AppColors.lightPrimary)),
                  const SizedBox(height: 12),
                  _HubTile(
                    icon: Icons.air_rounded,
                    title: 'Breathe with Me',
                    subtitle: 'Guided rhythmic breathing bubble',
                    containerColor: AppColors.calmGreenContainer,
                    onContainerColor: AppColors.onCalmGreenContainer,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const GuidedBreathingCircleScreen()),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _HubTile(
                    icon: Icons.graphic_eq_rounded,
                    title: 'Ambient Soundscapes',
                    subtitle: 'White noise, gentle rain & ocean',
                    containerColor: AppColors.sadBlueContainer,
                    onContainerColor: AppColors.onSadBlueContainer,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AmbientSoundPlayerScreen()),
                    ),
                  ),
                  const SizedBox(height: 12),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bubble_chart_rounded, color: AppColors.lightPrimary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Sensory Bubble Popper', style: textTheme.titleLarge),
                                  Text(
                                    'Tap gentle bubbles at your own pace',
                                    style: textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(() => _popped.fillRange(0, 5, false)),
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: List.generate(5, (i) {
                            final popped = _popped[i];
                            return GestureDetector(
                              onTap: () => setState(() => _popped[i] = !_popped[i]),
                              child: AnimatedScale(
                                scale: popped ? 0.85 : 1.0,
                                duration: const Duration(milliseconds: 180),
                                child: AnimatedOpacity(
                                  opacity: popped ? 0.35 : 1.0,
                                  duration: const Duration(milliseconds: 180),
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: popped
                                          ? AppColors.surfaceContainerHigh
                                          : AppColors.primaryContainer,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.sageGreen,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _HubTile(
                    icon: Icons.self_improvement_rounded,
                    title: '5-4-3-2-1 Grounding & Coping',
                    subtitle: 'Step-by-step sensory grounding & calm tools',
                    containerColor: AppColors.overwhelmedOrangeContainer,
                    onContainerColor: AppColors.onOverwhelmedOrangeContainer,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CopingStrategyCardScreen()),
                    ),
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

class _HubTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color containerColor;
  final Color onContainerColor;
  final VoidCallback onTap;

  const _HubTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.containerColor,
    required this.onContainerColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return StitchCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 30, color: onContainerColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

/// Screen 20: Guided Breathing Circle (4s Breathe In, 4s Hold, 4s Breathe Out)
class GuidedBreathingCircleScreen extends StatefulWidget {
  const GuidedBreathingCircleScreen({super.key});

  @override
  State<GuidedBreathingCircleScreen> createState() =>
      _GuidedBreathingCircleScreenState();
}

class _GuidedBreathingCircleScreenState
    extends State<GuidedBreathingCircleScreen> {
  static const _phases = [
    (label: 'Breathe In', seconds: 4, scale: 1.0),
    (label: 'Hold', seconds: 4, scale: 1.0),
    (label: 'Breathe Out', seconds: 4, scale: 0.65),
  ];

  int _phaseIndex = 0;
  int _remaining = 4;
  int _cyclesCompleted = 0;
  bool _running = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTicker();
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_running || !mounted) return;
      setState(() {
        if (_remaining > 1) {
          _remaining--;
        } else {
          _phaseIndex = (_phaseIndex + 1) % _phases.length;
          if (_phaseIndex == 0) _cyclesCompleted++;
          _remaining = _phases[_phaseIndex].seconds;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phase = _phases[_phaseIndex];
    final reduceMotion = context.select<AppState, bool>(
      (s) => s.activeChild.reduceMotion,
    );
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Guided Breathing')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Text(
                        '4-4-4 Calm Rhythm',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 6),
                      SensoryBadge(
                        icon: Icons.repeat_rounded,
                        label: 'Cycles completed: $_cyclesCompleted',
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 250,
                    child: Center(
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: reduceMotion ? 200 : 1200),
                        curve: Curves.easeInOut,
                        width: 220 * phase.scale,
                        height: 220 * phase.scale,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.sageGreen,
                            width: 4,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              phase.label,
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${_remaining}s',
                              style: textTheme.displaySmall?.copyWith(
                                color: AppColors.lightPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: _phases.map((p) {
                          final active = p.label == phase.label;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: StitchCard(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                                color: active
                                    ? AppColors.calmGreenContainer
                                    : AppColors.paperWhite,
                                borderColor: active
                                    ? AppColors.lightPrimary
                                    : AppColors.outlineVariant,
                                child: Column(
                                  children: [
                                    Text(
                                      p.label,
                                      style: textTheme.labelMedium,
                                      textAlign: TextAlign.center,
                                    ),
                                    Text('${p.seconds}s', style: textTheme.labelSmall),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => setState(() => _running = !_running),
                        icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        label: Text(_running ? 'Pause Rhythm' : 'Resume Rhythm'),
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

/// Screen 21: Ambient Soundscapes Player
class AmbientSoundPlayerScreen extends StatelessWidget {
  const AmbientSoundPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sound = context.watch<SoundService>();
    final textTheme = Theme.of(context).textTheme;
    const tracks = DefaultSeedData.defaultAmbientTracks;

    return Scaffold(
      appBar: AppBar(title: const Text('Ambient Soundscapes')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Mix gentle background sounds', style: textTheme.bodyMedium),
                  const SizedBox(height: 14),
                  ...tracks.map((track) {
                    final playing = sound.isPlaying(track.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: StitchCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        color: playing ? AppColors.primaryContainer : AppColors.paperWhite,
                        child: SwitchListTile(
                          value: playing,
                          onChanged: (_) => sound.toggleTrack(track),
                          secondary: Icon(
                            IconMapper.fromName(track.iconName),
                            color: AppColors.lightPrimary,
                          ),
                          title: Text(track.title, style: textTheme.titleMedium),
                          subtitle: Text(track.subtitle),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Master Volume', style: textTheme.titleMedium),
                            Text(
                              '${(sound.masterVolume * 100).round()}%',
                              style: textTheme.labelLarge?.copyWith(color: AppColors.lightPrimary),
                            ),
                          ],
                        ),
                        Slider(
                          value: sound.masterVolume,
                          onChanged: (v) => sound.setVolume(v),
                        ),
                        const SizedBox(height: 8),
                        Text('Sleep Timer', style: textTheme.labelLarge),
                        const SizedBox(height: 8),
                        Row(
                          children: [15, 30, 60].map((min) {
                            final selected = sound.sleepTimerMinutes == min;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Center(child: Text('$min min')),
                                  selected: selected,
                                  onSelected: (_) => sound.setSleepTimer(selected ? null : min),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () => sound.muteAll(),
                    icon: const Icon(Icons.volume_off_rounded),
                    label: const Text('Mute All'),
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

/// Screen 22: Visual Mood Check-In (UC-08)
class VisualMoodCheckInScreen extends StatelessWidget {
  const VisualMoodCheckInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Check-In'),
        actions: [
          IconButton(
            tooltip: 'Read aloud',
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () => TtsService.instance.speak(
              'How does your body feel right now? All feelings are okay. Tap one face.',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'How does your body feel right now?',
                    style: textTheme.displaySmall,
                  ),
                  const SizedBox(height: 6),
                  Text('All feelings are okay. Tap one face.', style: textTheme.bodyLarge),
                  const SizedBox(height: 18),
                  ...MoodType.values.map((mood) {
                    final style = MoodStyle.of(mood);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StitchCard(
                        color: style.container,
                        borderColor: style.accent,
                        onTap: () async {
                          await context.read<AppState>().logMood(mood: mood);
                          if (!context.mounted) return;
                          if (mood == MoodType.overwhelmedAnxious ||
                              mood == MoodType.angryMad) {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const CopingStrategyCardScreen(),
                              ),
                            );
                          } else if (mood == MoodType.sadTired) {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const CalmCornerHubScreen(showBackButton: true),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Logged: ${mood.title}')),
                            );
                            Navigator.of(context).pop();
                          }
                        },
                        child: Row(
                          children: [
                            Icon(mood.icon, size: 44, color: style.onContainer),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mood.title,
                                    style: textTheme.titleLarge?.copyWith(
                                      color: style.onContainer,
                                    ),
                                  ),
                                  Text(
                                    mood.subtitle,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: style.onContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, color: style.onContainer),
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

/// Screen 23: De-escalation Coping Strategy Card
class CopingStrategyCardScreen extends StatefulWidget {
  const CopingStrategyCardScreen({super.key});

  @override
  State<CopingStrategyCardScreen> createState() => _CopingStrategyCardScreenState();
}

class _CopingStrategyCardScreenState extends State<CopingStrategyCardScreen> {
  final Set<int> _selected = {};
  bool _helpNotified = false;

  static const _items = [
    (icon: Icons.water_drop_rounded, label: 'Drink cool water'),
    (icon: Icons.headphones_rounded, label: 'Wear noise-canceling headphones'),
    (icon: Icons.bed_rounded, label: 'Hug a pillow or blanket'),
  ];

  @override
  Widget build(BuildContext context) {
    final child = context.select<AppState, ChildProfile>((s) => s.activeChild);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Gentle Pause')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'You are safe. Pick a calming tool:',
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(_items.length, (i) {
                    final item = _items[i];
                    final picked = _selected.contains(i);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: StitchCard(
                        color: picked ? AppColors.primaryContainer : AppColors.paperWhite,
                        borderColor: picked ? AppColors.lightPrimary : AppColors.outlineVariant,
                        borderWidth: picked ? 2 : 1,
                        onTap: () => setState(() {
                          if (picked) {
                            _selected.remove(i);
                          } else {
                            _selected.add(i);
                          }
                        }),
                        child: Row(
                          children: [
                            Icon(item.icon, size: 30, color: AppColors.lightPrimary),
                            const SizedBox(width: 14),
                            Expanded(child: Text(item.label, style: textTheme.titleMedium)),
                            if (picked)
                              const Icon(Icons.check_circle_rounded, color: AppColors.lightPrimary),
                          ],
                        ),
                      ),
                    );
                  }),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: StitchCard(
                      color: AppColors.calmGreenContainer,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const GuidedBreathingCircleScreen(),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.air_rounded, size: 30, color: AppColors.onCalmGreenContainer),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Try 3 deep breaths',
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.onCalmGreenContainer,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                  StitchCard(
                    color: AppColors.overwhelmedOrangeContainer,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Guardian Contact Card', style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '${child.emergencyContactName} • ${child.emergencyContactPhone}',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () async {
                      await context.read<AppState>().triggerCaregiverHelpAlert();
                      if (mounted) setState(() => _helpNotified = true);
                    },
                    icon: const Icon(Icons.notifications_active_rounded),
                    label: const Text('Notify Caregiver for Help'),
                  ),
                  if (_helpNotified) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.calmGreenContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: AppColors.onCalmGreenContainer),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text('Caregiver alert logged and shown on the Guardian Dashboard.'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 24: Caregiver Mood & Incident Log
class CaregiverMoodIncidentLogScreen extends StatelessWidget {
  const CaregiverMoodIncidentLogScreen({super.key});

  Future<void> _addLogDialog(BuildContext context) async {
    MoodType mood = MoodType.happyCalm;
    final triggerCtrl = TextEditingController();
    final copingCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Mood / Incident Note'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<MoodType>(
                  initialValue: mood,
                  decoration: const InputDecoration(labelText: 'Observed Mood'),
                  items: MoodType.values
                      .map((m) => DropdownMenuItem(value: m, child: Text(m.title)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => mood = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: triggerCtrl,
                  decoration: const InputDecoration(labelText: 'Trigger / Context'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: copingCtrl,
                  decoration: const InputDecoration(labelText: 'Coping Strategy Used'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await context.read<AppState>().logMood(
                      mood: mood,
                      triggerTitle: triggerCtrl.text.trim().isEmpty
                          ? mood.title
                          : triggerCtrl.text.trim(),
                      copingStrategy: copingCtrl.text.trim(),
                      notes: copingCtrl.text.trim().isEmpty
                          ? mood.subtitle
                          : 'Used ${copingCtrl.text.trim()}.',
                      loggedBy: 'caregiver',
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    triggerCtrl.dispose();
    copingCtrl.dispose();
  }

  Future<String?> _exportTherapistPdf(AppState state) async {
    final doc = pw.Document();
    final child = state.activeChild;
    final doneTasks = state.routine.tasks.where((t) => t.isCompleted).length;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Autism Support Companion — Therapist Summary',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Paragraph(
            text:
                'Child: ${child.name} (Age ${child.age})\nGuardian: ${state.caregiver.fullName} (${state.caregiver.phone})\nGenerated: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
          ),
          pw.Paragraph(
            text:
                'Communication: ${child.communicationLevel} (${child.communicationNeeds})\nSound Sensitivity: ${child.soundSensitivity.toUpperCase()} | Sensitivities: ${child.sensitivities.join(', ')}\nRoutine Progress: $doneTasks / ${state.routine.tasks.length} tasks completed (${child.rewardStars} stars)',
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Mood & Sensory Incident Log',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Time', 'Mood', 'Trigger / Event', 'Notes'],
            data: state.moodLogs
                .map(
                  (e) => [
                    DateFormat('MMM d, h:mm a').format(e.createdAt),
                    e.mood.title,
                    e.triggerTitle,
                    e.notes,
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    if (kIsWeb) return 'PDF generated (${bytes.length} bytes)';
    try {
      final dir = await getApplicationDocumentsDirectory();
      final safeName = child.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
      final file = File('${dir.path}/therapist_report_$safeName.pdf');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (_) {
      return 'PDF generated (${bytes.length} bytes)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final logs = state.moodLogs;
    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.now();
    final weekDays = List.generate(7, (idx) {
      final day = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - idx));
      final dayLogs = logs.where(
        (l) =>
            l.createdAt.year == day.year &&
            l.createdAt.month == day.month &&
            l.createdAt.day == day.day,
      ).toList();
      final hasOverwhelmed = dayLogs.any(
        (l) =>
            l.mood == MoodType.overwhelmedAnxious ||
            l.mood == MoodType.angryMad,
      );
      return (
        label: DateFormat.E().format(day),
        count: dayLogs.length,
        hasOverwhelmed: hasOverwhelmed,
      );
    });
    final maxCount = weekDays.fold<int>(
      1,
      (prev, d) => d.count > prev ? d.count : prev,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood & Incident Log'),
        actions: [
          IconButton(
            tooltip: 'Add log entry',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _addLogDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Weekly sensory patterns', style: textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Last 7 Days', style: textTheme.titleMedium),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 108,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: weekDays.map((d) {
                              final barHeight =
                                  d.count == 0 ? 8.0 : 18.0 + (48.0 * (d.count / maxCount));
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text('${d.count}', style: textTheme.labelSmall),
                                  const SizedBox(height: 2),
                                  Container(
                                    width: 24,
                                    height: barHeight,
                                    decoration: BoxDecoration(
                                      color: d.count == 0
                                          ? AppColors.surfaceContainerHigh
                                          : (d.hasOverwhelmed
                                              ? AppColors.overwhelmedOrange
                                              : AppColors.sageGreen),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(d.label, style: textTheme.labelSmall),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...logs.map((entry) {
                    final style = MoodStyle.of(entry.mood);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: StitchCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                SensoryBadge(
                                  icon: entry.mood.icon,
                                  label: entry.mood.title,
                                  backgroundColor: style.container,
                                  foregroundColor: style.onContainer,
                                ),
                                Text(
                                  DateFormat('MMM d, h:mm a').format(entry.createdAt),
                                  style: textTheme.labelSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(entry.triggerTitle, style: textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(entry.notes, style: textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () async {
                      final savedPath = await _exportTherapistPdf(state);
                      if (!context.mounted) return;
                      showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Therapist PDF Exported'),
                          content: Text(
                            'Generated therapist report for ${state.activeChild.name} (${logs.length} mood entries, ${state.routine.tasks.where((t) => t.isCompleted).length}/${state.routine.tasks.length} tasks).\n\nSaved to:\n${savedPath ?? "app documents"}',
                          ),
                          actions: [
                            FilledButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Done'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text('Export PDF for Therapist'),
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
