import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/app_models.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stitch_components.dart';
import '../../aac/presentation/aac_screens.dart';
import '../../calm/presentation/calm_screens.dart';

/// Screen 6: User Profile & Needs (UC-03 & UC-10 Logout)
class UserProfileNeedsScreen extends StatelessWidget {
  final bool showBackButton;
  final VoidCallback? onOpenAac;

  const UserProfileNeedsScreen({
    super.key,
    this.showBackButton = false,
    this.onOpenAac,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    final mood = state.latestMood;
    final moodStyle = MoodStyle.of(mood);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        title: const Text('Profile & Needs'),
        actions: [
          IconButton(
            tooltip: 'Accessibility controls',
            icon: const Icon(Icons.accessibility_new_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AccessibilityControlsScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sensitivity settings',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const SensitivitySettingsScreen(),
              ),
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
                  StitchCard(
                    child: Row(
                      children: [
                        ChildAvatarView(
                          avatarKey: child.avatarKey,
                          avatarPath: child.avatarPath,
                          size: 68,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(child.name, style: textTheme.headlineSmall),
                              const SizedBox(height: 4),
                              Text(
                                'Age ${child.age} • ${state.routine.title}',
                                style: textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  InkWell(
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const VisualMoodCheckInScreen(),
                                      ),
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    child: SensoryBadge(
                                      icon: mood.icon,
                                      label: mood.title,
                                      backgroundColor: moodStyle.container,
                                      foregroundColor: moodStyle.onContainer,
                                    ),
                                  ),
                                  SensoryBadge(
                                    icon: Icons.star_rounded,
                                    label: '${child.rewardStars} Stars',
                                    backgroundColor: AppColors.energeticYellowContainer,
                                    foregroundColor: AppColors.onEnergeticYellowContainer,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.hearing_rounded, color: AppColors.lightPrimary),
                                const SizedBox(width: 8),
                                Text('Sensory Sensitivities', style: textTheme.titleLarge),
                              ],
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SensitivitySettingsScreen(),
                                ),
                              ),
                              child: const Text('Edit'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            SensoryBadge(
                              icon: Icons.volume_off_rounded,
                              label: 'Sound: ${child.soundSensitivity.toUpperCase()}',
                              backgroundColor: AppColors.surfaceContainerLow,
                              foregroundColor: AppColors.charcoalSlate,
                            ),
                            ...child.sensitivities.map(
                              (s) => SensoryBadge(
                                icon: Icons.spa_outlined,
                                label: s,
                                backgroundColor: AppColors.calmGreenContainer,
                                foregroundColor: AppColors.onCalmGreenContainer,
                              ),
                            ),
                          ],
                        ),
                        if (child.dietaryPreferences.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text('Dietary & Comfort Preferences', style: textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: child.dietaryPreferences
                                .map(
                                  (d) => Chip(
                                    label: Text(d),
                                    backgroundColor: AppColors.surfaceContainerLow,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StitchCard(
                    onTap: onOpenAac ??
                        () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const MainAacBoardScreen(showBackButton: true),
                              ),
                            ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.grid_view_rounded,
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Communication Level', style: textTheme.titleMedium),
                              Text(
                                '${child.communicationLevel} • ${child.preferTextInterface ? "Text Mode" : "Voice + Picture"}',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Emergency Contact', style: textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          '${child.emergencyContactName} • ${child.emergencyContactPhone}',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: () async {
                            final digits = child.emergencyContactPhone
                                .replaceAll(RegExp(r'[^0-9+]'), '');
                            final uri = Uri(scheme: 'tel', path: digits);
                            var launched = false;
                            try {
                              if (digits.isNotEmpty && await canLaunchUrl(uri)) {
                                launched = await launchUrl(uri);
                              }
                            } catch (_) {}
                            if (!launched && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Call ${child.emergencyContactName}: ${child.emergencyContactPhone}',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.call_rounded),
                          label: const Text('Call Guardian Now'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await showCaregiverPinDialog(context);
                      if (ok && context.mounted) {
                        context.read<AppState>().enterPortal(UserPortal.caregiver);
                      }
                    },
                    icon: const Icon(Icons.shield_outlined),
                    label: const Text('Switch to Caregiver Portal'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Confirm Logout'),
                          content: const Text(
                            'Are you sure you want to sign out and return to the portal selection screen?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text('Stay'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: const Text('Logout'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        await context.read<AppState>().logout();
                      }
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Logout'),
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

/// Screen 7: Sensitivity Settings (UC-03)
class SensitivitySettingsScreen extends StatefulWidget {
  const SensitivitySettingsScreen({super.key});

  @override
  State<SensitivitySettingsScreen> createState() =>
      _SensitivitySettingsScreenState();
}

class _SensitivitySettingsScreenState extends State<SensitivitySettingsScreen> {
  late String _soundLevel;
  late double _visualContrast;
  late double _motionTolerance;
  late List<String> _dietary;
  late TextEditingController _phoneCtrl;
  late TextEditingController _needsCtrl;

  static const _dietOptions = [
    'Apple Slices',
    'Gluten-Free',
    'No Crunchy Textures',
    'Cool Water',
    'Soft Foods',
  ];

  @override
  void initState() {
    super.initState();
    final child = context.read<AppState>().activeChild;
    _soundLevel = child.soundSensitivity;
    _visualContrast = child.visualContrast.toDouble();
    _motionTolerance = child.motionTolerance.toDouble();
    _dietary = List.of(child.dietaryPreferences);
    _phoneCtrl = TextEditingController(text: child.emergencyContactPhone);
    _needsCtrl = TextEditingController(text: child.communicationNeeds);
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _needsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Sensitivity Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Customize ${child.name}'s sensory profile", style: textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sound Sensitivity', style: textTheme.titleLarge),
                        const SizedBox(height: 12),
                        Row(
                          children: ['low', 'medium', 'high'].map((lvl) {
                            final selected = _soundLevel == lvl;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Center(
                                    child: Text(lvl[0].toUpperCase() + lvl.substring(1)),
                                  ),
                                  selected: selected,
                                  onSelected: (_) => setState(() => _soundLevel = lvl),
                                ),
                              ),
                            );
                          }).toList(),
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
                            Text('Visual Contrast', style: textTheme.titleLarge),
                            Text(
                              _visualContrast <= 2
                                  ? 'Ultra Soft'
                                  : (_visualContrast >= 4 ? 'High Contrast' : 'Soft Cream'),
                              style: textTheme.labelMedium?.copyWith(color: AppColors.lightPrimary),
                            ),
                          ],
                        ),
                        Slider(
                          value: _visualContrast,
                          min: 1,
                          max: 5,
                          divisions: 4,
                          onChanged: (v) => setState(() => _visualContrast = v),
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Ultra Soft'),
                            Text('Balanced'),
                            Text('High Contrast'),
                          ],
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
                            Text('Motion Tolerance', style: textTheme.titleLarge),
                            Text(
                              _motionTolerance == 1
                                  ? 'Minimal'
                                  : (_motionTolerance == 2 ? 'Smooth' : 'Standard'),
                              style: textTheme.labelMedium?.copyWith(color: AppColors.lightPrimary),
                            ),
                          ],
                        ),
                        Slider(
                          value: _motionTolerance,
                          min: 1,
                          max: 3,
                          divisions: 2,
                          onChanged: (v) => setState(() => _motionTolerance = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dietary & Snack Preferences', style: textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _dietOptions.map((item) {
                            final active = _dietary.contains(item);
                            return FilterChip(
                              label: Text(item),
                              selected: active,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _dietary.add(item);
                                  } else {
                                    _dietary.remove(item);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  StitchCard(
                    child: Column(
                      children: [
                        TextField(
                          controller: _needsCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Communication Needs',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Emergency Phone Number',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () async {
                      await state.updateActiveChild(
                        child.copyWith(
                          soundSensitivity: _soundLevel,
                          visualContrast: _visualContrast.round(),
                          motionTolerance: _motionTolerance.round(),
                          dietaryPreferences: _dietary,
                          communicationNeeds: _needsCtrl.text.trim(),
                          emergencyContactPhone: _phoneCtrl.text.trim(),
                        ),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sensory preferences saved')),
                      );
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save Preferences'),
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

/// Screen 8: Accessibility Controls (UC-09)
class AccessibilityControlsScreen extends StatelessWidget {
  const AccessibilityControlsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Accessibility Controls')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Text, speech & sensory comfort', style: textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.paperWhite,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.spa_rounded, color: AppColors.lightPrimary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LIVE PREVIEW',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.onPrimaryContainer,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text(
                                'Take a slow, calm breath.',
                                style: textTheme.titleLarge?.copyWith(
                                  color: AppColors.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Test voice',
                          onPressed: () => TtsService.instance.speak('Take a slow, calm breath.'),
                          icon: const Icon(Icons.volume_up_rounded),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Font Size', style: textTheme.titleMedium),
                            Text(
                              '${(child.fontScale * 100).round()}%',
                              style: textTheme.labelLarge?.copyWith(color: AppColors.lightPrimary),
                            ),
                          ],
                        ),
                        Slider(
                          value: child.fontScale.clamp(0.85, 1.35),
                          min: 0.85,
                          max: 1.35,
                          divisions: 5,
                          onChanged: (v) => state.updateActiveChild(child.copyWith(fontScale: v)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  StitchCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: SwitchListTile(
                      value: child.highContrast,
                      onChanged: (v) => state.updateActiveChild(child.copyWith(highContrast: v)),
                      title: Text('High Contrast Mode', style: textTheme.titleMedium),
                      subtitle: const Text('Stronger borders and darker ink'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(height: 12),
                  StitchCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('TTS Voice Rate', style: textTheme.titleMedium),
                            Text(
                              '${child.ttsRate.toStringAsFixed(2)}x',
                              style: textTheme.labelLarge?.copyWith(color: AppColors.lightPrimary),
                            ),
                          ],
                        ),
                        Slider(
                          value: child.ttsRate.clamp(0.3, 0.8),
                          min: 0.3,
                          max: 0.8,
                          divisions: 10,
                          onChanged: (v) => state.updateActiveChild(child.copyWith(ttsRate: v)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  StitchCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: SwitchListTile(
                      value: child.reduceMotion,
                      onChanged: (v) => state.updateActiveChild(child.copyWith(reduceMotion: v)),
                      title: Text('Reduce Screen Motion', style: textTheme.titleMedium),
                      subtitle: const Text('Disables fast sliding transitions'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(height: 12),
                  StitchCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: SwitchListTile(
                      value: child.muteSfx,
                      onChanged: (v) => state.updateActiveChild(child.copyWith(muteSfx: v)),
                      title: Text('Mute Sound Effects', style: textTheme.titleMedium),
                      subtitle: const Text('Silences tap chimes; keeps AAC voice'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(height: 12),
                  StitchCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: SwitchListTile(
                      value: child.preferTextInterface,
                      onChanged: (v) =>
                          state.updateActiveChild(child.copyWith(preferTextInterface: v)),
                      title: Text('Text-Only Interface (No Auto-Speech)', style: textTheme.titleMedium),
                      subtitle: const Text('Tap Speak button manually instead of auto-speaking'),
                      contentPadding: EdgeInsets.zero,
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
