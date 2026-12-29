import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../data/default_seed_data.dart';
import '../models/app_models.dart';
import '../services/supabase_sync_service.dart';
import '../services/tts_service.dart';

class AppState extends ChangeNotifier {
  static const _kCaregiverKey = 'asc_caregiver_v1';
  static const _kChildrenKey = 'asc_children_v1';
  static const _kActiveChildIdKey = 'asc_active_child_id_v1';
  static const _kAacCardsKey = 'asc_aac_cards_v1';
  static const _kRoutineKey = 'asc_routine_v1';
  static const _kMoodLogsKey = 'asc_mood_logs_v1';
  static const _kCompletedScenariosKey = 'asc_completed_scenarios_v1';
  static const _kLanguageKey = 'asc_language_v1';

  final Uuid _uuid = const Uuid();
  SharedPreferences? _prefs;

  UserPortal _portal = UserPortal.splash;
  CaregiverAccount _caregiver = DefaultSeedData.defaultCaregiver;
  List<ChildProfile> _children = List.of(DefaultSeedData.defaultChildren);
  String _activeChildId = DefaultSeedData.defaultChildren.first.id;
  List<AacCard> _aacCards = List.of(DefaultSeedData.defaultAacCards);
  final List<String> _sentenceWords = [];
  VisualRoutine _routine = DefaultSeedData.defaultRoutine();
  List<MoodEntry> _moodLogs = DefaultSeedData.defaultMoodLogs();
  List<SocialScenario> _scenarios = List.of(DefaultSeedData.defaultSocialScenarios);
  String _guidanceLanguage = 'en';
  String? _caregiverHelpAlert;
  bool _rememberCaregiver = true;

  UserPortal get portal => _portal;
  CaregiverAccount get caregiver => _caregiver;
  List<ChildProfile> get children => List.unmodifiable(_children);
  ChildProfile get activeChild => _children.firstWhere(
        (c) => c.id == _activeChildId,
        orElse: () => _children.first,
      );
  List<AacCard> get aacCards => List.unmodifiable(_aacCards);
  List<String> get sentenceWords => List.unmodifiable(_sentenceWords);
  String get sentenceText => _sentenceWords.join(' ');
  VisualRoutine get routine => _routine;
  List<MoodEntry> get moodLogs => List.unmodifiable(_moodLogs);
  List<SocialScenario> get scenarios => List.unmodifiable(_scenarios);
  String get guidanceLanguage => _guidanceLanguage;
  String? get caregiverHelpAlert => _caregiverHelpAlert;
  bool get rememberCaregiver => _rememberCaregiver;
  bool get isSupabaseConnected => SupabaseSyncService.instance.isReady;

  MoodType get latestMood =>
      _moodLogs.isNotEmpty ? _moodLogs.first.mood : MoodType.happyCalm;

  /// Next incomplete routine task with reminders enabled, if any.
  RoutineTask? get nextUpcomingReminderTask {
    for (final task in _routine.tasks) {
      if (!task.isCompleted && task.reminderEnabled) return task;
    }
    return null;
  }

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _loadFromPrefs();
    } catch (e) {
      debugPrint('SharedPreferences load fallback: $e');
    }
    if (SupabaseSyncService.instance.hasAuthenticatedUser) {
      await hydrateFromSupabase();
    }
    await TtsService.instance.setRate(activeChild.ttsRate);
    notifyListeners();
  }

  Future<void> hydrateFromSupabase() async {
    final snapshot = await SupabaseSyncService.instance.fetchCaregiverSnapshot();
    if (snapshot == null) return;

    if (snapshot.caregiver != null) {
      _caregiver = snapshot.caregiver!;
    }
    if (snapshot.children.isNotEmpty) {
      _children = snapshot.children;
      _activeChildId = _children.first.id;
    } else {
      // Seed initial child & routine into Supabase on first cloud login
      final seededChild = activeChild.copyWith();
      await SupabaseSyncService.instance.upsertChildProfile(seededChild);
      await SupabaseSyncService.instance.upsertRoutine(_routine, seededChild.id);
    }

    if (snapshot.customAacCards.isNotEmpty) {
      final merged = <String, AacCard>{
        for (final c in DefaultSeedData.defaultAacCards) c.id: c,
        for (final c in snapshot.customAacCards) c.id: c,
      };
      _aacCards = merged.values.toList();
    }
    if (snapshot.routine != null && snapshot.routine!.tasks.isNotEmpty) {
      _routine = snapshot.routine!;
    }
    if (snapshot.moodLogs.isNotEmpty) {
      _moodLogs = snapshot.moodLogs;
    }
    if (snapshot.completedScenarioIds.isNotEmpty) {
      _scenarios = _scenarios
          .map((s) => s.copyWith(isCompleted: snapshot.completedScenarioIds.contains(s.id)))
          .toList();
    }

    await _saveAll();
    notifyListeners();
  }

  void _loadFromPrefs() {
    final prefs = _prefs;
    if (prefs == null) return;

    final cgJson = prefs.getString(_kCaregiverKey);
    if (cgJson != null) {
      _caregiver = CaregiverAccount.fromJson(
        jsonDecode(cgJson) as Map<String, dynamic>,
      );
    }

    final childrenJson = prefs.getString(_kChildrenKey);
    if (childrenJson != null) {
      final list = jsonDecode(childrenJson) as List;
      if (list.isNotEmpty) {
        _children = list
            .map((e) => ChildProfile.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    }

    _activeChildId = prefs.getString(_kActiveChildIdKey) ?? _children.first.id;

    final aacJson = prefs.getString(_kAacCardsKey);
    if (aacJson != null) {
      final list = jsonDecode(aacJson) as List;
      if (list.isNotEmpty) {
        _aacCards = list
            .map((e) => AacCard.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    }

    final routineJson = prefs.getString(_kRoutineKey);
    if (routineJson != null) {
      _routine = VisualRoutine.fromJson(
        jsonDecode(routineJson) as Map<String, dynamic>,
      );
    }

    final moodJson = prefs.getString(_kMoodLogsKey);
    if (moodJson != null) {
      final list = jsonDecode(moodJson) as List;
      if (list.isNotEmpty) {
        _moodLogs = list
            .map((e) => MoodEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    }

    final completedIds = prefs.getStringList(_kCompletedScenariosKey);
    if (completedIds != null) {
      _scenarios = _scenarios
          .map((s) => s.copyWith(isCompleted: completedIds.contains(s.id)))
          .toList();
    }

    _guidanceLanguage = prefs.getString(_kLanguageKey) ?? 'en';
  }

  Future<void> _saveAll() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_kCaregiverKey, jsonEncode(_caregiver.toJson()));
    await prefs.setString(
      _kChildrenKey,
      jsonEncode(_children.map((c) => c.toJson()).toList()),
    );
    await prefs.setString(_kActiveChildIdKey, _activeChildId);
    await prefs.setString(
      _kAacCardsKey,
      jsonEncode(_aacCards.map((a) => a.toJson()).toList()),
    );
    await prefs.setString(_kRoutineKey, jsonEncode(_routine.toJson()));
    await prefs.setString(
      _kMoodLogsKey,
      jsonEncode(_moodLogs.map((m) => m.toJson()).toList()),
    );
    await prefs.setStringList(
      _kCompletedScenariosKey,
      _scenarios.where((s) => s.isCompleted).map((s) => s.id).toList(),
    );
    await prefs.setString(_kLanguageKey, _guidanceLanguage);
  }

  // --- Navigation & Auth Flows (UC-01, UC-02, UC-10) ---

  void enterPortal(UserPortal portal) {
    _portal = portal;
    notifyListeners();
  }

  Future<String?> registerFamily({
    required String guardianName,
    required String email,
    required String password,
    required String childName,
    required int childAge,
    required String avatarKey,
    String? avatarPath,
    String phone = '',
    String address = '',
  }) async {
    String? remoteUserId;
    if (SupabaseSyncService.instance.isReady) {
      try {
        remoteUserId = await SupabaseSyncService.instance.signUpCaregiver(
          email: email,
          password: password,
          fullName: guardianName,
        );
      } catch (e) {
        return e.toString();
      }
    }

    final caregiverId = remoteUserId ?? _caregiver.id;
    _caregiver = CaregiverAccount(
      id: caregiverId,
      fullName: guardianName.trim().isEmpty ? 'Elena Carter' : guardianName.trim(),
      email: email.trim(),
      phone: phone.trim().isEmpty ? '(555) 234-8910' : phone.trim(),
      address: address.trim(),
    );

    String? resolvedAvatarPath = avatarPath ??
        (avatarKey == 'bear' ? 'assets/images/avatar_bear.png' : null);

    if (avatarPath != null &&
        !avatarPath.startsWith('assets/') &&
        SupabaseSyncService.instance.hasAuthenticatedUser) {
      final uploaded = await SupabaseSyncService.instance.uploadImage(
        bucket: 'avatars',
        localPath: avatarPath,
        fileName: 'child_${_uuid.v4()}.jpg',
      );
      if (uploaded != null) {
        resolvedAvatarPath = uploaded;
      }
    }

    final newChild = ChildProfile(
      id: _uuid.v4(),
      caregiverId: caregiverId,
      name: childName.trim().isEmpty ? 'Leo' : childName.trim(),
      age: childAge,
      avatarKey: avatarKey,
      avatarPath: resolvedAvatarPath,
      emergencyContactName: '${_caregiver.fullName} (Guardian)',
      emergencyContactPhone: _caregiver.phone,
    );

    _children = [newChild, ..._children.where((c) => c.name != newChild.name)];
    _activeChildId = newChild.id;
    _portal = UserPortal.caregiver;

    await _saveAll();
    await SupabaseSyncService.instance.upsertCaregiverProfile(_caregiver);
    await SupabaseSyncService.instance.upsertChildProfile(newChild);
    await SupabaseSyncService.instance.upsertRoutine(_routine, newChild.id);
    notifyListeners();
    return null;
  }

  Future<String?> signInCaregiver({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    _rememberCaregiver = rememberMe;
    if (SupabaseSyncService.instance.isReady) {
      try {
        await SupabaseSyncService.instance.signInCaregiver(
          email: email,
          password: password,
        );
        await hydrateFromSupabase();
      } catch (e) {
        return e.toString();
      }
    }
    _caregiver = _caregiver.copyWith(email: email.trim());
    _portal = UserPortal.caregiver;
    await _saveAll();
    notifyListeners();
    return null;
  }

  Future<String?> sendPasswordReset(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (SupabaseSyncService.instance.isReady) {
      try {
        await SupabaseSyncService.instance.resetPassword(trimmed);
      } catch (e) {
        return e.toString();
      }
    }
    return null;
  }

  Future<void> selectChildForVisualLogin(String childId) async {
    _activeChildId = childId;
    await TtsService.instance.setRate(activeChild.ttsRate);
    await _saveAll();
    notifyListeners();
  }

  Future<void> completeChildVisualLogin(String childId) async {
    _activeChildId = childId;
    _portal = UserPortal.child;
    await TtsService.instance.setRate(activeChild.ttsRate);
    await _saveAll();
    notifyListeners();
  }

  Future<void> logout() async {
    await SupabaseSyncService.instance.signOut();
    _portal = UserPortal.splash;
    notifyListeners();
  }

  bool verifyCaregiverPin(String pin) => pin.trim() == _caregiver.caregiverPin;

  // --- Profile, Sensitivity & Accessibility (UC-03, UC-09) ---

  Future<void> updateActiveChild(ChildProfile updated) async {
    final idx = _children.indexWhere((c) => c.id == updated.id);
    if (idx >= 0) {
      _children[idx] = updated;
    } else {
      _children.insert(0, updated);
    }
    await TtsService.instance.setRate(updated.ttsRate);
    await _saveAll();
    await SupabaseSyncService.instance.upsertChildProfile(updated);
    notifyListeners();
  }

  Future<void> updateCaregiverPin(String newPin) async {
    if (newPin.trim().length < 4) return;
    _caregiver = _caregiver.copyWith(caregiverPin: newPin.trim());
    await _saveAll();
    await SupabaseSyncService.instance.upsertCaregiverProfile(_caregiver);
    notifyListeners();
  }

  Future<void> setGuidanceLanguage(String langCode) async {
    _guidanceLanguage = langCode;
    await _saveAll();
    await SupabaseSyncService.instance.upsertCaregiverProfile(
      _caregiver.copyWith(preferredLanguage: langCode),
    );
    notifyListeners();
  }

  // --- AAC Communication Tools (UC-05) ---

  List<AacCard> cardsForCategory(AacCategory category) {
    return _aacCards.where((c) => c.category == category).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<void> tapAacCard(AacCard card) async {
    _sentenceWords.add(card.label);
    notifyListeners();
    if (!activeChild.preferTextInterface) {
      await TtsService.instance.speak(card.ttsPhrase);
    }
  }

  void clearSentence() {
    _sentenceWords.clear();
    notifyListeners();
  }

  void removeLastWord() {
    if (_sentenceWords.isNotEmpty) {
      _sentenceWords.removeLast();
      notifyListeners();
    }
  }

  Future<void> speakSentence() async {
    if (_sentenceWords.isEmpty) return;
    await TtsService.instance.speak(sentenceText);
  }

  Future<void> addCustomAacCard({
    required String label,
    required AacCategory category,
    String iconName = 'star',
    String? imagePath,
  }) async {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return;
    final cardId = _uuid.v4();
    var resolvedImage = imagePath;

    if (imagePath != null && SupabaseSyncService.instance.hasAuthenticatedUser) {
      final uploaded = await SupabaseSyncService.instance.uploadImage(
        bucket: 'aac-media',
        localPath: imagePath,
        fileName: 'aac_$cardId.jpg',
      );
      if (uploaded != null) {
        resolvedImage = uploaded;
      }
    }

    final card = AacCard(
      id: cardId,
      category: category,
      label: trimmed,
      ttsPhrase: trimmed,
      iconName: iconName,
      imagePath: resolvedImage,
      isCustom: true,
      sortOrder: _aacCards.length + 1,
    );
    _aacCards = [..._aacCards, card];
    await _saveAll();
    await SupabaseSyncService.instance.upsertAacCard(card, activeChild.id);
    notifyListeners();
  }

  Future<void> deleteCustomAacCard(String cardId) async {
    _aacCards = _aacCards.where((c) => !(c.id == cardId && c.isCustom)).toList();
    await _saveAll();
    await SupabaseSyncService.instance.deleteAacCard(cardId);
    notifyListeners();
  }

  // --- Visual Routine & Task Management (UC-06) ---

  Future<void> completeTask(String taskId) async {
    final idx = _routine.tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;

    final task = _routine.tasks[idx];
    if (!task.isCompleted) {
      final updatedTasks = List<RoutineTask>.from(_routine.tasks);
      updatedTasks[idx] = task.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );
      _routine = _routine.copyWith(tasks: updatedTasks);

      final updatedChild = activeChild.copyWith(
        rewardStars: activeChild.rewardStars + task.rewardStars,
      );
      await updateActiveChild(updatedChild);
      await SupabaseSyncService.instance.upsertRoutine(_routine, activeChild.id);
      notifyListeners();
    }
  }

  Future<void> resetDailyRoutineProgress() async {
    final resetTasks = _routine.tasks
        .map((t) => t.copyWith(isCompleted: false))
        .toList();
    _routine = _routine.copyWith(tasks: resetTasks);
    await _saveAll();
    await SupabaseSyncService.instance.upsertRoutine(_routine, activeChild.id);
    notifyListeners();
  }

  Future<void> saveRoutine(VisualRoutine updatedRoutine) async {
    _routine = updatedRoutine;
    await _saveAll();
    await SupabaseSyncService.instance.upsertRoutine(_routine, activeChild.id);
    notifyListeners();
  }

  // --- Mood Check-In, De-Escalation & Incident Log (UC-08) ---

  Future<void> logMood({
    required MoodType mood,
    String? triggerTitle,
    String copingStrategy = '',
    String notes = '',
    String loggedBy = 'child',
  }) async {
    final entry = MoodEntry(
      id: _uuid.v4(),
      mood: mood,
      triggerTitle: triggerTitle ?? mood.title,
      copingStrategy: copingStrategy,
      notes: notes.isEmpty ? mood.subtitle : notes,
      loggedBy: loggedBy,
      createdAt: DateTime.now(),
    );
    _moodLogs = [entry, ..._moodLogs];
    await _saveAll();
    await SupabaseSyncService.instance.insertMoodLog(entry, activeChild.id);
    notifyListeners();
  }

  Future<void> triggerCaregiverHelpAlert() async {
    _caregiverHelpAlert =
        '${activeChild.name} tapped "Notify Caregiver for Help" from Coping Tools.';
    await logMood(
      mood: MoodType.overwhelmedAnxious,
      triggerTitle: 'Child requested caregiver support',
      copingStrategy: 'Gentle Pause / De-escalation card',
      notes: '${activeChild.name} asked for calm assistance.',
      loggedBy: 'child',
    );
    notifyListeners();
  }

  void dismissCaregiverAlert() {
    _caregiverHelpAlert = null;
    notifyListeners();
  }

  // --- Social Skills Training (UC-07) ---

  Future<void> completeScenario(String scenarioId) async {
    var newlyCompleted = false;
    _scenarios = _scenarios.map((s) {
      if (s.id == scenarioId) {
        if (!s.isCompleted) newlyCompleted = true;
        return s.copyWith(isCompleted: true);
      }
      return s;
    }).toList();

    if (newlyCompleted) {
      await updateActiveChild(
        activeChild.copyWith(rewardStars: activeChild.rewardStars + 2),
      );
    } else {
      await _saveAll();
    }
    await SupabaseSyncService.instance.upsertSocialProgress(
      activeChild.id,
      scenarioId,
      2,
    );
    notifyListeners();
  }
}
