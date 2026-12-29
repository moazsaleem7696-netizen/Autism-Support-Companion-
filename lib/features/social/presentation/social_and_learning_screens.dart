import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/data/default_seed_data.dart';
import '../../../core/models/app_models.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/icon_mapper.dart';
import '../../../core/widgets/stitch_components.dart';

/// Screen 25: Social Skills Library (UC-07)
class SocialSkillsLibraryScreen extends StatelessWidget {
  const SocialSkillsLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scenarios = context.watch<AppState>().scenarios;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Play & Learn Stories')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Practice calm social situations', style: textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  ...scenarios.map((scenario) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StitchCard(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                InteractiveScenarioSimulationScreen(scenario: scenario),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: scenario.isCompleted
                                    ? AppColors.calmGreenContainer
                                    : AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                IconMapper.fromName(scenario.iconName),
                                color: AppColors.lightPrimary,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(scenario.title, style: textTheme.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(scenario.subtitle, style: textTheme.labelMedium),
                                ],
                              ),
                            ),
                            Icon(
                              scenario.isCompleted
                                  ? Icons.star_rounded
                                  : Icons.play_circle_outline_rounded,
                              color: scenario.isCompleted
                                  ? AppColors.energeticYellow
                                  : AppColors.lightPrimary,
                              size: 30,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  StitchCard(
                    color: AppColors.primaryContainer,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LearningFlashcardsScreen(),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.menu_book_rounded, size: 32, color: AppColors.onPrimaryContainer),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Early Learning Cards', style: textTheme.titleLarge),
                              const Text('Alphabets, Numbers & Shapes with voice'),
                            ],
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
      ),
    );
  }
}

/// Screen 26: Interactive Social Scenario Simulation
class InteractiveScenarioSimulationScreen extends StatefulWidget {
  final SocialScenario scenario;

  const InteractiveScenarioSimulationScreen({super.key, required this.scenario});

  @override
  State<InteractiveScenarioSimulationScreen> createState() =>
      _InteractiveScenarioSimulationScreenState();
}

class _InteractiveScenarioSimulationScreenState
    extends State<InteractiveScenarioSimulationScreen> {
  ScenarioOption? _selected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scenario = widget.scenario;

    return Scaffold(
      appBar: AppBar(
        title: Text(scenario.title),
        actions: [
          IconButton(
            tooltip: 'Read story aloud',
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () => TtsService.instance.speak(scenario.prompt),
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
                  StitchCard(
                    color: AppColors.primaryContainer,
                    child: Column(
                      children: [
                        Icon(
                          IconMapper.fromName(scenario.iconName),
                          size: 56,
                          color: AppColors.onPrimaryContainer,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          scenario.prompt,
                          style: textTheme.titleLarge?.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...scenario.options.map((opt) {
                    final chosen = _selected?.id == opt.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StitchCard(
                        color: chosen
                            ? (opt.isPositive
                                ? AppColors.calmGreenContainer
                                : AppColors.overwhelmedOrangeContainer)
                            : AppColors.paperWhite,
                        borderColor: chosen ? AppColors.lightPrimary : AppColors.outlineVariant,
                        borderWidth: chosen ? 2 : 1,
                        onTap: () async {
                          setState(() => _selected = opt);
                          await TtsService.instance.speak(opt.feedback);
                          if (opt.isPositive && context.mounted) {
                            await context.read<AppState>().completeScenario(scenario.id);
                          }
                        },
                        child: Row(
                          children: [
                            Icon(
                              IconMapper.fromName(opt.iconName),
                              size: 32,
                              color: AppColors.lightPrimary,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(opt.label, style: textTheme.titleMedium),
                                  Text(opt.hint, style: textTheme.labelMedium),
                                ],
                              ),
                            ),
                            if (chosen && opt.isPositive)
                              const Icon(Icons.star_rounded, color: AppColors.energeticYellow, size: 28),
                          ],
                        ),
                      ),
                    );
                  }),
                  if (_selected != null) ...[
                    const SizedBox(height: 6),
                    StitchCard(
                      color: _selected!.isPositive
                          ? AppColors.calmGreenContainer
                          : AppColors.sadBlueContainer,
                      child: Row(
                        children: [
                          Icon(
                            _selected!.isPositive
                                ? Icons.star_rounded
                                : Icons.lightbulb_outline_rounded,
                            color: AppColors.lightPrimary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(_selected!.feedback, style: textTheme.bodyLarge),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Back to Stories'),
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

/// Interactive Learning Screen (Alphabets, Numbers, Shapes — modernized from FlutterFlow)
class LearningFlashcardsScreen extends StatefulWidget {
  const LearningFlashcardsScreen({super.key});

  @override
  State<LearningFlashcardsScreen> createState() =>
      _LearningFlashcardsScreenState();
}

class _LearningFlashcardsScreenState extends State<LearningFlashcardsScreen> {
  int _tab = 0;

  static final _letters = List.generate(26, (i) {
    final upper = String.fromCharCode(65 + i);
    final lower = String.fromCharCode(97 + i);
    return '$upper$lower';
  });
  static final _numbers = List.generate(12, (i) => '${i + 1}');
  static const _shapes = [
    ('Circle', Icons.circle_outlined),
    ('Square', Icons.square_outlined),
    ('Triangle', Icons.change_history_rounded),
    ('Star', Icons.star_border_rounded),
    ('Heart', Icons.favorite_border_rounded),
    ('Diamond', Icons.diamond_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Early Learning')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Alphabets')),
                      ButtonSegment(value: 1, label: Text('Numbers')),
                      ButtonSegment(value: 2, label: Text('Shapes')),
                    ],
                    selected: {_tab},
                    onSelectionChanged: (s) => setState(() => _tab = s.first),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.builder(
                      itemCount: _tab == 0
                          ? _letters.length
                          : (_tab == 1 ? _numbers.length : _shapes.length),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.0,
                      ),
                      itemBuilder: (ctx, i) {
                        if (_tab == 2) {
                          final shape = _shapes[i];
                          return StitchCard(
                            onTap: () => TtsService.instance.speak(shape.$1),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(shape.$2, size: 36, color: AppColors.lightPrimary),
                                const SizedBox(height: 6),
                                Text(shape.$1, style: textTheme.labelLarge),
                              ],
                            ),
                          );
                        }
                        final label = _tab == 0 ? _letters[i] : _numbers[i];
                        final speakText = _tab == 0 ? label[0] : label;
                        return StitchCard(
                          onTap: () => TtsService.instance.speak(speakText),
                          color: i.isEven
                              ? AppColors.primaryContainer
                              : AppColors.energeticYellowContainer,
                          child: Center(
                            child: Text(label, style: textTheme.headlineMedium),
                          ),
                        );
                      },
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

/// Parents Guidance (English & Urdu) — carried forward & polished from current design
class ParentsGuidanceScreen extends StatelessWidget {
  const ParentsGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.guidanceLanguage;
    final items = DefaultSeedData.defaultGuidance
        .where((g) => g.language == lang)
        .toList();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Parents Guidance')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('English')),
                      ButtonSegment(value: 'ur', label: Text('اردو (Urdu)')),
                    ],
                    selected: {lang},
                    onSelectionChanged: (s) => state.setGuidanceLanguage(s.first),
                  ),
                  const SizedBox(height: 16),
                  ...items.map(
                    (g) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StitchCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SensoryBadge(
                                  icon: Icons.menu_book_rounded,
                                  label: g.durationLabel,
                                ),
                                IconButton(
                                  tooltip: 'Listen',
                                  onPressed: () =>
                                      TtsService.instance.speak('${g.title}. ${g.summary}'),
                                  icon: const Icon(Icons.volume_up_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              g.title,
                              style: textTheme.titleLarge,
                              textDirection: lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              g.summary,
                              style: textTheme.bodyMedium,
                              textDirection: lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () async {
                                  final uri = Uri.tryParse(g.url);
                                  if (uri == null) return;
                                  var opened = false;
                                  try {
                                    if (await canLaunchUrl(uri)) {
                                      opened = await launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  } catch (_) {}
                                  if (!opened && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Resource link: ${g.url}')),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                                label: const Text('Open Full Resource'),
                              ),
                            ),
                          ],
                        ),
                      ),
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

/// FAQ Screen (from current design)
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Frequently Asked Questions')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: DefaultSeedData.defaultFaqs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (ctx, i) {
            final faq = DefaultSeedData.defaultFaqs[i];
            return StitchCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ExpansionTile(
                shape: const Border(),
                title: Text(faq.question, style: textTheme.titleMedium),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(faq.answer, style: textTheme.bodyMedium),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
