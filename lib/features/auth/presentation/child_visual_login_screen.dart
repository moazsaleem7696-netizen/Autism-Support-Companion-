import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/services/tts_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stitch_components.dart';
import 'caregiver_auth_screens.dart';

/// Screen 4: Child Visual Login (UC-02 Picture/Icon Login)
class ChildVisualLoginScreen extends StatefulWidget {
  const ChildVisualLoginScreen({super.key});

  @override
  State<ChildVisualLoginScreen> createState() => _ChildVisualLoginScreenState();
}

class _ChildVisualLoginScreenState extends State<ChildVisualLoginScreen> {
  String? _selectedChildId;
  final List<String> _tappedShapes = [];
  bool _showHint = false;
  String? _feedback;

  static const _shapes = [
    (key: 'circle', label: 'Circle', icon: Icons.circle_outlined),
    (key: 'triangle', label: 'Triangle', icon: Icons.change_history_rounded),
    (key: 'star', label: 'Star', icon: Icons.star_rounded),
  ];

  bool _sequenceMatches(List<String> expected) {
    if (_tappedShapes.length != expected.length) return false;
    for (var i = 0; i < expected.length; i++) {
      if (_tappedShapes[i] != expected[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final children = state.children;
    final selectedId = _selectedChildId ?? state.activeChild.id;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visual Login'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: () => TtsService.instance.speak(
                'Who is playing today? Tap your picture, then tap your 3 shapes.',
              ),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Listen'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Who is playing today?',
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap your picture, then tap your 3 shapes',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: children.length.clamp(1, 4),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.05,
                    ),
                    itemBuilder: (ctx, i) {
                      final child = children[i];
                      final isSelected = child.id == selectedId;
                      return StitchCard(
                        onTap: () {
                          setState(() {
                            _selectedChildId = child.id;
                            _tappedShapes.clear();
                            _feedback = null;
                          });
                          state.selectChildForVisualLogin(child.id);
                          TtsService.instance.speak('Hi ${child.name}');
                        },
                        color: isSelected
                            ? AppColors.primaryContainer
                            : AppColors.paperWhite,
                        borderColor: isSelected
                            ? AppColors.lightPrimary
                            : AppColors.outlineVariant,
                        borderWidth: isSelected ? 2 : 1,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ChildAvatarView(
                              avatarKey: child.avatarKey,
                              avatarPath: child.avatarPath,
                              size: 64,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              child.name,
                              style: textTheme.titleLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              child.avatarKey[0].toUpperCase() +
                                  child.avatarKey.substring(1),
                              style: textTheme.labelMedium,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  StitchCard(
                    child: Column(
                      children: [
                        Text(
                          'Tap your 3 shapes (${_tappedShapes.length}/3)',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (idx) {
                            final filled = idx < _tappedShapes.length;
                            return Container(
                              width: 18,
                              height: 18,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: filled
                                    ? AppColors.lightPrimary
                                    : AppColors.surfaceContainerHigh,
                                shape: BoxShape.circle,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: _shapes.map((s) {
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: OutlinedButton(
                                  onPressed: () {
                                    final expected = state.children
                                        .firstWhere(
                                          (c) => c.id == selectedId,
                                          orElse: () => state.activeChild,
                                        )
                                        .visualLoginSequence;
                                    setState(() {
                                      _feedback = null;
                                      if (_tappedShapes.length < 3) {
                                        _tappedShapes.add(s.key);
                                      } else {
                                        _tappedShapes
                                          ..clear()
                                          ..add(s.key);
                                      }
                                      if (_tappedShapes.length == expected.length &&
                                          !_sequenceMatches(expected)) {
                                        _feedback = 'Almost! Tap your 3 shapes in order.';
                                      }
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(48, 64),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(s.icon, size: 28),
                                      const SizedBox(height: 4),
                                      Text(s.label, style: textTheme.labelSmall),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        if (_feedback != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _feedback!,
                            style: textTheme.labelMedium?.copyWith(color: AppColors.errorSoft),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: () => setState(() => _showHint = !_showHint),
                          icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                          label: Text(_showHint ? 'Hide pattern hint' : 'Show pattern hint'),
                        ),
                        if (_showHint) ...[
                          Text(
                            'Pattern: ${state.children.firstWhere((c) => c.id == selectedId, orElse: () => state.activeChild).visualLoginSequence.map((e) => e[0].toUpperCase() + e.substring(1)).join(' • ')}',
                            style: textTheme.labelMedium?.copyWith(color: AppColors.lightPrimary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () async {
                      final selectedChild = state.children.firstWhere(
                        (c) => c.id == selectedId,
                        orElse: () => state.activeChild,
                      );
                      if (!_sequenceMatches(selectedChild.visualLoginSequence)) {
                        setState(() {
                          _tappedShapes.clear();
                          _feedback =
                              'Tap your 3 shapes first (${selectedChild.visualLoginSequence.map((e) => e[0].toUpperCase() + e.substring(1)).join(' • ')}).';
                        });
                        return;
                      }
                      await state.completeChildVisualLogin(selectedId);
                      if (!context.mounted) return;
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                    icon: const Icon(Icons.lock_open_rounded),
                    label: const Text('Enter Home'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const CaregiverLoginScreen(),
                      ),
                    ),
                    child: const Text('Caregiver Sign In instead'),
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
