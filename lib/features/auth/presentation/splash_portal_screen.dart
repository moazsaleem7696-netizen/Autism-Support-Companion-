import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/models/app_models.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stitch_components.dart';
import '../../profile/presentation/profile_and_settings_screens.dart';
import 'caregiver_auth_screens.dart';
import 'child_visual_login_screen.dart';

/// Screen 1: Splash & Portal Selection (Caregiver & Therapist vs. Child Visual Login)
class SplashPortalScreen extends StatelessWidget {
  const SplashPortalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final activeChild = context.select<AppState, ChildProfile>((s) => s.activeChild);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SensoryBadge(
                        icon: Icons.spa_rounded,
                        label: 'Sensory-Safe Mode',
                      ),
                      StitchRoundIconButton(
                        icon: Icons.accessibility_new_rounded,
                        tooltip: 'Accessibility settings',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AccessibilityControlsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Container(
                      width: 170,
                      height: 170,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.paperWhite,
                        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        child: Image.asset(
                          'assets/images/splash_hero.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.spa_rounded,
                            size: 72,
                            color: AppColors.sageGreen,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Autism Support Companion',
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A calm, predictable daily space for ${activeChild.name}, caregivers, and therapists.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CaregiverLoginScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.shield_outlined),
                    label: const Text('Caregiver & Therapist Portal'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChildVisualLoginScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.grid_view_rounded),
                    label: const Text('Quick Sensory Login (Child)'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CaregiverRegistrationScreen(),
                      ),
                    ),
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    child: const Text('New family? Create a family account'),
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
