import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/models/app_models.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/icon_mapper.dart';
import '../../../core/widgets/stitch_components.dart';
import '../../calm/presentation/calm_screens.dart';

/// Screen 11: Main AAC Board (UC-05 Communication Tools)
class MainAacBoardScreen extends StatelessWidget {
  final bool showBackButton;

  const MainAacBoardScreen({super.key, this.showBackButton = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final cards = state.cardsForCategory(AacCategory.basicNeeds);
    final customCards = state.cardsForCategory(AacCategory.custom);
    final allDisplayed = [...cards, ...customCards];
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        title: const Text('AAC Talk Board'),
        actions: [
          IconButton(
            tooltip: 'AAC Categories',
            icon: const Icon(Icons.category_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AacCategoriesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Add custom AAC card',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CustomAacCreatorScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SentenceStripBar(
                    words: state.sentenceWords,
                    onSpeak: state.speakSentence,
                    onClear: state.clearSentence,
                    onBackspace: state.removeLastWord,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Tap pictures to build a message',
                          style: textTheme.labelLarge,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AacCategoriesScreen()),
                        ),
                        icon: const Icon(Icons.grid_view_rounded, size: 18),
                        label: const Text('Categories'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.builder(
                      itemCount: allDisplayed.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.96,
                      ),
                      itemBuilder: (ctx, idx) {
                        final card = allDisplayed[idx];
                        return _AacTile(
                          card: card,
                          onTap: () => state.tapAacCard(card),
                          onLongPress: card.isCustom
                              ? () => _confirmDeleteCustomCard(context, state, card)
                              : null,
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

  Future<void> _confirmDeleteCustomCard(
    BuildContext context,
    AppState state,
    AacCard card,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Custom Card'),
        content: Text('Remove "${card.label}" from the AAC board?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await state.deleteCustomAacCard(card.id);
    }
  }
}

class _SentenceStripBar extends StatelessWidget {
  final List<String> words;
  final VoidCallback onSpeak;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  const _SentenceStripBar({
    required this.words,
    required this.onSpeak,
    required this.onClear,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return StitchCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: words.isEmpty
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Sentence strip (tap cards below)...',
                      style: textTheme.bodyMedium,
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: words
                        .map(
                          (w) => Chip(
                            label: Text(w, style: textTheme.labelLarge),
                            backgroundColor: AppColors.primaryContainer,
                            side: BorderSide.none,
                          ),
                        )
                        .toList(),
                  ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: words.isEmpty ? null : onSpeak,
                  icon: const Icon(Icons.volume_up_rounded),
                  label: const Text('Speak'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Undo last word',
                onPressed: words.isEmpty ? null : onBackspace,
                style: IconButton.styleFrom(minimumSize: const Size(48, 56)),
                icon: const Icon(Icons.backspace_outlined),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: words.isEmpty ? null : onClear,
                  child: const Text('Clear'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AacTile extends StatelessWidget {
  final AacCard card;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _AacTile({
    required this.card,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final path = card.imagePath;
    Widget visual;
    if (path != null && (path.startsWith('http://') || path.startsWith('https://'))) {
      visual = ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          path,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _iconBadge(),
        ),
      );
    } else if (path != null && !kIsWeb && File(path).existsSync()) {
      visual = ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(path),
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _iconBadge(),
        ),
      );
    } else {
      visual = _iconBadge();
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: StitchCard(
        onTap: onTap,
        radius: AppTheme.radiusLg,
        padding: const EdgeInsets.all(10),
        color: card.isCustom ? AppColors.primaryContainer : AppColors.paperWhite,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            visual,
            const SizedBox(height: 8),
            Text(
              card.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.charcoalSlate,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconBadge() {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        IconMapper.fromName(card.iconName),
        color: AppColors.onPrimaryContainer,
        size: 26,
      ),
    );
  }
}

/// Screen 12: AAC Category Selection
class AacCategoriesScreen extends StatelessWidget {
  const AacCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('AAC Categories')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Choose a picture board', style: textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: AacCategory.values.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.35,
                    ),
                    itemBuilder: (ctx, idx) {
                      final cat = AacCategory.values[idx];
                      return StitchCard(
                        onTap: () {
                          if (cat == AacCategory.feelings) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const VisualMoodCheckInScreen(),
                              ),
                            );
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AacCategoryBoardScreen(category: cat),
                              ),
                            );
                          }
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(cat.icon, size: 34, color: AppColors.lightPrimary),
                            const SizedBox(height: 10),
                            Text(
                              cat.label,
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium,
                            ),
                          ],
                        ),
                      );
                    },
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

/// Screen 13: AAC Food & Drink Board (and general category board viewer)
class AacCategoryBoardScreen extends StatelessWidget {
  final AacCategory category;

  const AacCategoryBoardScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final cards = state.cardsForCategory(category);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(category.label),
        actions: [
          IconButton(
            tooltip: 'Add card to ${category.label}',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CustomAacCreatorScreen(initialCategory: category),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Tap items to add to sentence', style: textTheme.bodyMedium),
                  const SizedBox(height: 10),
                  _SentenceStripBar(
                    words: state.sentenceWords,
                    onSpeak: state.speakSentence,
                    onClear: state.clearSentence,
                    onBackspace: state.removeLastWord,
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: cards.isEmpty
                        ? Center(
                            child: Text(
                              'No cards in this category yet. Tap + to add one.',
                              style: textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : GridView.builder(
                            itemCount: cards.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.96,
                            ),
                            itemBuilder: (ctx, i) {
                              final card = cards[i];
                              return _AacTile(
                                card: card,
                                onTap: () => state.tapAacCard(card),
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

/// Screen 14: Custom AAC Card Creator (Caregiver board builder)
class CustomAacCreatorScreen extends StatefulWidget {
  final AacCategory initialCategory;

  const CustomAacCreatorScreen({
    super.key,
    this.initialCategory = AacCategory.basicNeeds,
  });

  @override
  State<CustomAacCreatorScreen> createState() => _CustomAacCreatorScreenState();
}

class _CustomAacCreatorScreenState extends State<CustomAacCreatorScreen> {
  final _labelCtrl = TextEditingController(text: 'My Blue Blanket');
  late AacCategory _category;
  String _selectedIcon = 'star';
  String? _pickedImagePath;

  static const _iconChoices = [
    ('star', 'Favorite'),
    ('bed', 'Comfort'),
    ('water_drop', 'Drink'),
    ('nutrition', 'Snack'),
    ('toys', 'Toy'),
    ('home', 'Home'),
  ];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery);
      if (file != null && mounted) {
        setState(() => _pickedImagePath = file.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo picker unavailable on this device; using icon.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Custom AAC Card')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Caregiver board builder', style: textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  StitchCard(
                    onTap: _pickPhoto,
                    child: Column(
                      children: [
                        if (_pickedImagePath != null &&
                            !kIsWeb &&
                            File(_pickedImagePath!).existsSync())
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(
                              File(_pickedImagePath!),
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.add_a_photo_rounded,
                              size: 32,
                              color: AppColors.lightPrimary,
                            ),
                          ),
                        const SizedBox(height: 10),
                        Text(
                          'Upload Real Photo / Choose Picture',
                          style: textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Familiar photos help children recognize items faster',
                          style: textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _labelCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Card Label / Spoken Phrase',
                      hintText: 'e.g., My Blue Blanket',
                    ),
                  ),
                  const SizedBox(height: 14),
                  StitchCard(
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Audio Voiceover Preview'),
                              Text('Hear how TTS speaks this card'),
                            ],
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => TtsService.instance.speak(_labelCtrl.text),
                          icon: const Icon(Icons.volume_up_rounded),
                          label: const Text('Test'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<AacCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Select Category'),
                    items: AacCategory.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  Text('Fallback Icon', style: textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _iconChoices.map((choice) {
                      final selected = _selectedIcon == choice.$1;
                      return ChoiceChip(
                        avatar: Icon(IconMapper.fromName(choice.$1), size: 18),
                        label: Text(choice.$2),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedIcon = choice.$1),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () async {
                      await context.read<AppState>().addCustomAacCard(
                            label: _labelCtrl.text,
                            category: _category,
                            iconName: _selectedIcon,
                            imagePath: _pickedImagePath,
                          );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Custom AAC card saved to board')),
                      );
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save to Board'),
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
