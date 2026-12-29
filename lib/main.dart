import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/models/app_models.dart';
import 'core/services/sound_service.dart';
import 'core/services/supabase_sync_service.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/splash_portal_screen.dart';
import 'features/caregiver/presentation/caregiver_dashboard_screen.dart';
import 'features/home/presentation/child_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseSyncService.instance.initialize();

  final appState = AppState();
  await appState.initialize();

  runApp(AutismSupportCompanionApp(appState: appState));
}

class AutismSupportCompanionApp extends StatelessWidget {
  final AppState? appState;
  final bool useGoogleFonts;

  const AutismSupportCompanionApp({
    super.key,
    this.appState,
    this.useGoogleFonts = true,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>(
          create: (_) => appState ?? AppState(),
        ),
        ChangeNotifierProvider<SoundService>(
          create: (_) => SoundService(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final state = context.watch<AppState>();
          final child = state.activeChild;

          return MaterialApp(
            title: 'Autism Support Companion',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(
              highContrast: child.highContrast,
              useGoogleFonts: useGoogleFonts,
            ),
            builder: (context, widget) {
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(child.fontScale.clamp(0.85, 1.35)),
                ),
                child: widget ?? const SizedBox.shrink(),
              );
            },
            home: switch (state.portal) {
              UserPortal.splash => const SplashPortalScreen(),
              UserPortal.caregiver => const CaregiverDashboardScreen(),
              UserPortal.child => const ChildPortalShell(),
            },
          );
        },
      ),
    );
  }
}
