import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class StitchCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;
  final double radius;

  const StitchCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderColor,
    this.borderWidth = 1,
    this.onTap,
    this.radius = AppTheme.radiusXl,
  });

  @override
  Widget build(BuildContext context) {
    final highContrast = context.select<AppState, bool>(
      (s) => s.activeChild.highContrast,
    );
    final effectiveBorder = borderColor ??
        (highContrast ? AppColors.charcoalSlate : AppColors.outlineVariant);
    final effectiveWidth = highContrast && borderWidth < 1.5 ? 1.5 : borderWidth;

    final card = Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.paperWhite,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: effectiveBorder, width: effectiveWidth),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: child,
      ),
    );

    if (onTap == null) return card;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: card,
      ),
    );
  }
}

class SensoryBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const SensoryBadge({
    super.key,
    required this.icon,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.primaryContainer;
    final fg = foregroundColor ?? AppColors.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class StitchRoundIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? iconColor;

  const StitchRoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: backgroundColor ?? AppColors.paperWhite,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Icon(
            icon,
            size: 22,
            color: iconColor ?? AppColors.charcoalSlate,
          ),
        ),
      ),
    );
  }
}

class ChildAvatarView extends StatelessWidget {
  final String avatarKey;
  final String? avatarPath;
  final double size;

  const ChildAvatarView({
    super.key,
    required this.avatarKey,
    this.avatarPath,
    this.size = 64,
  });

  static const Map<String, ({IconData icon, Color bg, Color fg})> _presets = {
    'bear': (
      icon: Icons.pets_rounded,
      bg: AppColors.calmGreenContainer,
      fg: AppColors.onCalmGreenContainer,
    ),
    'star': (
      icon: Icons.star_rounded,
      bg: AppColors.energeticYellowContainer,
      fg: AppColors.onEnergeticYellowContainer,
    ),
    'train': (
      icon: Icons.train_rounded,
      bg: AppColors.sadBlueContainer,
      fg: AppColors.onSadBlueContainer,
    ),
    'flower': (
      icon: Icons.local_florist_rounded,
      bg: AppColors.overwhelmedOrangeContainer,
      fg: AppColors.onOverwhelmedOrangeContainer,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final path = avatarPath;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('assets/')) {
        return ClipOval(
          child: Image.asset(
            path,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _fallbackCircle(),
          ),
        );
      }
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return ClipOval(
          child: Image.network(
            path,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _fallbackCircle(),
          ),
        );
      }
      if (!kIsWeb && File(path).existsSync()) {
        return ClipOval(
          child: Image.file(
            File(path),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _fallbackCircle(),
          ),
        );
      }
    }
    return _fallbackCircle();
  }

  Widget _fallbackCircle() {
    final preset = _presets[avatarKey] ?? _presets['bear']!;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: preset.bg,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Icon(preset.icon, size: size * 0.52, color: preset.fg),
    );
  }
}

class ChildBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const ChildBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.calendar_today_rounded, label: 'Schedule'),
      (icon: Icons.chat_bubble_rounded, label: 'AAC Talk'),
      (icon: Icons.spa_rounded, label: 'Calm'),
      (icon: Icons.person_rounded, label: 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.paperWhite,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final item = items[i];
            final selected = i == currentIndex;
            final fg = selected ? AppColors.lightPrimary : AppColors.onSurfaceVariant;
            return Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primaryContainer : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon, size: 22, color: fg),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: fg,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Caregiver PIN verification dialog so children do not accidentally leave Child
/// Mode or modify caregiver routines and settings.
Future<bool> showCaregiverPinDialog(BuildContext context) async {
  final state = context.read<AppState>();
  final controller = TextEditingController();
  String? error;

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        backgroundColor: AppColors.warmCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        title: const Text('Caregiver Verification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your 4-digit Caregiver PIN to open Caregiver Portal (default: ${state.caregiver.caregiverPin}).',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'Caregiver PIN',
                errorText: error,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (state.verifyCaregiverPin(controller.text)) {
                Navigator.of(ctx).pop(true);
              } else {
                setState(() => error = 'Incorrect PIN');
              }
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
  return ok ?? false;
}

class MoodStyle {
  final Color container;
  final Color onContainer;
  final Color accent;

  const MoodStyle({
    required this.container,
    required this.onContainer,
    required this.accent,
  });

  static MoodStyle of(MoodType mood) {
    switch (mood) {
      case MoodType.happyCalm:
        return const MoodStyle(
          container: AppColors.calmGreenContainer,
          onContainer: AppColors.onCalmGreenContainer,
          accent: AppColors.calmGreen,
        );
      case MoodType.energeticSilly:
        return const MoodStyle(
          container: AppColors.energeticYellowContainer,
          onContainer: AppColors.onEnergeticYellowContainer,
          accent: AppColors.energeticYellow,
        );
      case MoodType.sadTired:
        return const MoodStyle(
          container: AppColors.sadBlueContainer,
          onContainer: AppColors.onSadBlueContainer,
          accent: AppColors.sadBlue,
        );
      case MoodType.overwhelmedAnxious:
        return const MoodStyle(
          container: AppColors.overwhelmedOrangeContainer,
          onContainer: AppColors.onOverwhelmedOrangeContainer,
          accent: AppColors.overwhelmedOrange,
        );
      case MoodType.angryMad:
        return const MoodStyle(
          container: AppColors.coralSoftContainer,
          onContainer: AppColors.onCoralSoftContainer,
          accent: AppColors.coralSoft,
        );
    }
  }
}
