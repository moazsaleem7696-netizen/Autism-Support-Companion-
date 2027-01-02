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

  static const _allPrefKeys = <String>[
    _kCaregiverKey,
    _kChildrenKey,
    _kActiveChildIdKey,
    _kAacCardsKey,
    _kRoutineKey,
    _kMoodLogsKey,
    _kCompletedScenariosKey,
    _kLanguageKey,
  ];

  final Uuid _uuid = const Uuid();
  SharedPreferences? _prefs;

  /// Local cache namespace. Cloud accounts use their auth user id so one
  /// account can never read another account's cached data. Offline/demo mode
  /// uses the "local" namespace.
  String _storageScope = 'local';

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
  ChildProfile get activeChild {
    if (_children.isEmpty) return DefaultSeedData.defaultChildren.first;
    return _children.firstWhere(
      (c) => c.id == _activeChildId,
      orElse: () => _children.first,
    );
  }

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

  String _scopedKey(String baseKey) => '${baseKey}__$_storageScope';

  String _friendlyError(Object error) =>
      error.toString().replaceFirst('Exception: ', '').trim();

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _clearLegacyUnscopedPrefs();
    } catch (e) {
      debugPrint('SharedPreferences load fallback: $e');
    }

    _storageScope = SupabaseSyncService.instance.currentUserId ?? 'local';
    _loadFromPrefs();

    if (SupabaseSyncService.instance.hasAuthenticatedUser) {
      await hydrateFromSupabase();
    }
    await TtsService.instance.setRate(activeChild.ttsRate);
    notifyListeners();
  }

  void _resetToDefaults() {
    _caregiver = DefaultSeedData.defaultCaregiver;
    _children = List.of(DefaultSeedData.defaultChildren);
    _activeChildId = _children.first.id;
    _aacCards = List.of(DefaultSeedData.defaultAacCards);
    _sentenceWords.clear();
    _routine = DefaultSeedData.defaultRoutine();
    _moodLogs = DefaultSeedData.defaultMoodLogs();
    _scenarios = List.of(DefaultSeedData.defaultSocialScenarios);
    _guidanceLanguage = 'en';
    _caregiverHelpAlert = null;
  }

  ChildProfile _seedChildFor(CaregiverAccount caregiver) {
    return ChildProfile(
      id: _uuid.v4(),
      caregiverId: caregiver.id,
      name: 'My Child',
      age: 7,
      avatarKey: 'bear',
      avatarPath: 'assets/images/avatar_bear.png',
      emergencyContactName:
          caregiver.fullName.trim().isEmpty ? 'Guardian' : '${caregiver.fullName} (Guardian)',
      emergencyContactPhone: caregiver.phone,
      rewardStars: 0,
    );
  }

  /// Removes cached data written by older app versions that stored every
  /// account under the same keys.
  Future<void> _clearLegacyUnscopedPrefs() async {
    final prefs = _prefs;
    if (prefs == null) return;
    for (final key in _allPrefKeys) {
      if (prefs.containsKey(key)) {
        await prefs.remove(key);
      }
    }
  }

  Future<void> _clearScopedPrefs(String scope) async {
    final prefs = _prefs;
    if (prefs == null) return;
    for (final key in _allPrefKeys) {
      await prefs.remove('${key}__$scope');
    }
  }

  Future<bool> hydrateFromSupabase() async {
    final service = SupabaseSyncService.instance;
    final userId = service.currentUserId;
    if (userId == null) return false;

    final snapshot = await service.fetchCaregiverSnapshot();
    if (snapshot == null) return false;

    if (_storageScope != userId) {
      _storageScope = userId;
      _resetToDefaults();
    }

    await _applyRemoteSnapshot(snapshot, userId);

    await _saveAll();
    notifyListeners();
    return true;
  }

  Future<void> _applyRemoteSnapshot(
    SupabaseHydrationData snapshot,
    String userId,
  ) async {
    final service = SupabaseSyncService.instance;

    // 1. Caregiver profile — only the authenticated user's own row.
    final remoteCaregiver = snapshot.caregiver;
    if (remoteCaregiver != null) {
      _caregiver = remoteCaregiver.id == userId
          ? remoteCaregiver
          : CaregiverAccount(
              id: userId,
              fullName: remoteCaregiver.fullName,
              email: remoteCaregiver.email,
              phone: remoteCaregiver.phone,
              address: remoteCaregiver.address,
              preferredLanguage: remoteCaregiver.preferredLanguage,
              caregiverPin: remoteCaregiver.caregiverPin,
            );
    } else {
      final metadataName = service.currentUserFullName?.trim() ?? '';
      _caregiver = CaregiverAccount(
        id: userId,
        fullName: metadataName.isEmpty ? 'Caregiver' : metadataName,
        email: service.currentUserEmail ?? '',
        phone: '',
        address: '',
        caregiverPin: '1234',
      );
      await service.upsertCaregiverProfile(_caregiver);
    }

    // 2. Children — replace entirely; never keep stale/default children.
    if (snapshot.children.isNotEmpty) {
      _children = List.of(snapshot.children);
      _activeChildId = _children.first.id;
    } else {
      final seeded = _seedChildFor(_caregiver);
      _children = [seeded];
      _activeChildId = seeded.id;
      await service.upsertChildProfile(seeded);
    }

    // 3. AAC cards — global defaults + only this child's custom cards.
    _aacCards = [
      ...DefaultSeedData.defaultAacCards,
      ...snapshot.customAacCards,
    ];

    // 4. Routine — replace entirely; seed a fresh per-child routine if none.
    if (snapshot.routine != null) {
      _routine = snapshot.routine!;
    } else {
      _routine = DefaultSeedData.defaultRoutine();
      await service.upsertRoutine(_routine, activeChild.id);
    }

    // 5. Mood logs & social progress — always replace, including with empty.
    _moodLogs = List.of(snapshot.moodLogs);
    _scenarios = DefaultSeedData.defaultSocialScenarios
        .map((s) => s.copyWith(
              isCompleted: snapshot.completedScenarioIds.contains(s.id),
            ))
        .toList();

    _sentenceWords.clear();
    _caregiverHelpAlert = null;
    _guidanceLanguage = _caregiver.preferredLanguage;
    await TtsService.instance.setRate(activeChild.ttsRate);
  }

  void _loadFromPrefs() {
    final prefs = _prefs;
    if (prefs == null) return;

    final cgJson = prefs.getString(_scopedKey(_kCaregiverKey));
    if (cgJson != null) {
      _caregiver = CaregiverAccount.fromJson(
        jsonDecode(cgJson) as Map<String, dynamic>,
      );
    }

    final childrenJson = prefs.getString(_scopedKey(_kChildrenKey));
    if (childrenJson != null) {
      final list = jsonDecode(childrenJson) as List;
      if (list.isNotEmpty) {
        _children = list
            .map((e) => ChildProfile.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    }

    _activeChildId = prefs.getString(_scopedKey(_kActiveChildIdKey)) ?? _children.first.id;

    final aacJson = prefs.getString(_scopedKey(_kAacCardsKey));
    if (aacJson != null) {
      final list = jsonDecode(aacJson) as List;
      if (list.isNotEmpty) {
        _aacCards = list
            .map((e) => AacCard.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    }

    final routineJson = prefs.getString(_scopedKey(_kRoutineKey));
    if (routineJson != null) {
      _routine = VisualRoutine.fromJson(
        jsonDecode(routineJson) as Map<String, dynamic>,
      );
    }

    final moodJson = prefs.getString(_scopedKey(_kMoodLogsKey));
    if (moodJson != null) {
      final list = jsonDecode(moodJson) as List;
      _moodLogs = list
          .map((e) => MoodEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final completedIds = prefs.getStringList(_scopedKey(_kCompletedScenariosKey));
    if (completedIds != null) {
      _scenarios = _scenarios
          .map((s) => s.copyWith(isCompleted: completedIds.contains(s.id)))
          .toList();
    }

    _guidanceLanguage = prefs.getString(_scopedKey(_kLanguageKey)) ?? 'en';
  }

  Future<void> _saveAll() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _scopedKey(_kCaregiverKey),
      jsonEncode(_caregiver.toJson()),
    );
    await prefs.setString(
      _scopedKey(_kChildrenKey),
      jsonEncode(_children.map((c) => c.toJson()).toList()),
    );
    await prefs.setString(_scopedKey(_kActiveChildIdKey), _activeChildId);
    await prefs.setString(
      _scopedKey(_kAacCardsKey),
      jsonEncode(_aacCards.map((a) => a.toJson()).toList()),
    );
    await prefs.setString(
      _scopedKey(_kRoutineKey),
      jsonEncode(_routine.toJson()),
    );
    await prefs.setString(
      _scopedKey(_kMoodLogsKey),
      jsonEncode(_moodLogs.map((m) => m.toJson()).toList()),
    );
    await prefs.setStringList(
      _scopedKey(_kCompletedScenariosKey),
      _scenarios.where((s) => s.isCompleted).map((s) => s.id).toList(),
    );
    await prefs.setString(_scopedKey(_kLanguageKey), _guidanceLanguage);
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
    final service = SupabaseSyncService.instance;
    String? remoteUserId;
    if (service.isReady) {
      try {
        remoteUserId = await service.signUpCaregiver(
          email: email,
          password: password,
          fullName: guardianName,
        );
      } catch (e) {
        return _friendlyError(e);
      }
      if (remoteUserId == null || !service.hasAuthenticatedUser) {
        return 'Unable to create your account right now. Please try signing in.';
      }
    }

    final caregiverId = remoteUserId ?? _uuid.v4();

    // Start from a completely clean local state for the new account.
    _storageScope = remoteUserId ?? 'local';
    _caregiver = CaregiverAccount(
      id: caregiverId,
      fullName: guardianName.trim().isEmpty ? 'Caregiver' : guardianName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
    );
    _children = [];
    _aacCards = List.of(DefaultSeedData.defaultAacCards);
    _sentenceWords.clear();
    _routine = DefaultSeedData.defaultRoutine();
    _moodLogs = [];
    _scenarios = DefaultSeedData.defaultSocialScenarios
        .map((s) => s.copyWith(isCompleted: false))
        .toList();
    _guidanceLanguage = 'en';
    _caregiverHelpAlert = null;

    String? resolvedAvatarPath = avatarPath ??
        (avatarKey == 'bear' ? 'assets/images/avatar_bear.png' : null);

    if (avatarPath != null &&
        !avatarPath.startsWith('assets/') &&
        service.hasAuthenticatedUser) {
      final uploaded = await service.uploadImage(
        bucket: 'avatars',
        localPath: avatarPath,
        fileName: 'child_${caregiverId}_${_uuid.v4()}.jpg',
      );
      if (uploaded != null) {
        resolvedAvatarPath = uploaded;
      }
    }

    final newChild = ChildProfile(
      id: _uuid.v4(),
      caregiverId: caregiverId,
      name: childName.trim().isEmpty ? 'My Child' : childName.trim(),
      age: childAge,
      avatarKey: avatarKey,
      avatarPath: resolvedAvatarPath,
      emergencyContactName: '${_caregiver.fullName} (Guardian)',
      emergencyContactPhone: _caregiver.phone,
      rewardStars: 0,
    );

    _children = [newChild];
    _activeChildId = newChild.id;
    _portal = UserPortal.caregiver;

    await _saveAll();
    if (service.hasAuthenticatedUser) {
      await service.upsertCaregiverProfile(_caregiver);
      await service.upsertChildProfile(newChild);
      await service.upsertRoutine(_routine, newChild.id);
    }
    notifyListeners();
    return null;
  }

  Future<String?> signInCaregiver({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    _rememberCaregiver = rememberMe;
    final service = SupabaseSyncService.instance;

    if (service.isReady) {
      String? userId;
      try {
        userId = await service.signInCaregiver(
          email: email,
          password: password,
        );
      } catch (e) {
        return _friendlyError(e);
      }
      if (userId == null || !service.hasAuthenticatedUser) {
        return 'Sign in failed. Please check your email and password.';
      }

      // Isolate this account before loading anything from the cloud.
      _storageScope = userId;
      _resetToDefaults();
      _loadFromPrefs();

      final loaded = await hydrateFromSupabase();
      if (!loaded) {
        await service.signOut();
        _storageScope = 'local';
        _resetToDefaults();
        notifyListeners();
        return 'Unable to load your account data. Please check your connection and try again.';
      }

      _portal = UserPortal.caregiver;
      await _saveAll();
      notifyListeners();
      return null;
    }

    // Offline/demo mode (Supabase not configured).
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
        return _friendlyError(e);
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
    final previousScope = _storageScope;
    await SupabaseSyncService.instance.signOut();
    await _clearScopedPrefs(previousScope);
    _storageScope = 'local';
    _resetToDefaults();
    _rememberCaregiver = false;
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
