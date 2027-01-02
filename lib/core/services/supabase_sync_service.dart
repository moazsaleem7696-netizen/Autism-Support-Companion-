import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/app_models.dart';

class SupabaseHydrationData {
  final CaregiverAccount? caregiver;
  final List<ChildProfile> children;
  final List<AacCard> customAacCards;
  final VisualRoutine? routine;
  final List<MoodEntry> moodLogs;
  final Set<String> completedScenarioIds;

  const SupabaseHydrationData({
    this.caregiver,
    this.children = const [],
    this.customAacCards = const [],
    this.routine,
    this.moodLogs = const [],
    this.completedScenarioIds = const {},
  });
}

/// Cloud backend service backed by Supabase Auth, PostgreSQL, and Storage.
/// Automatically becomes active when `SUPABASE_URL` and `SUPABASE_ANON_KEY`
/// are supplied via `--dart-define`; otherwise operates as a safe no-op so
/// offline local persistence works seamlessly.
class SupabaseSyncService {
  SupabaseSyncService._();
  static final SupabaseSyncService instance = SupabaseSyncService._();

  bool _initialized = false;

  bool get isReady => _initialized && SupabaseConfig.isConfigured;

  SupabaseClient? get _client => isReady ? Supabase.instance.client : null;

  bool get hasAuthenticatedUser => _client?.auth.currentUser != null;

  String? get currentUserId => _client?.auth.currentUser?.id;

  String? get currentUserEmail => _client?.auth.currentUser?.email;

  String? get currentUserFullName =>
      _client?.auth.currentUser?.userMetadata?['full_name']?.toString();

  Future<void> initialize() async {
    if (_initialized || !SupabaseConfig.isConfigured) return;
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.anonKey,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Supabase init skipped: $e');
    }
  }

  Future<String?> signUpCaregiver({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final client = _client;
    if (client == null) return null;
    final res = await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
    if (res.session == null) {
      throw Exception(
        'Account created, but email confirmation is required before signing in. '
        'Please confirm your email, then log in.',
      );
    }
    return res.session!.user.id;
  }

  Future<String?> signInCaregiver({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) return null;
    final res = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return res.user?.id;
  }

  Future<void> resetPassword(String email) async {
    final client = _client;
    if (client == null) return;
    await client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }

  Future<void> upsertCaregiverProfile(CaregiverAccount account) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      await client.from('profiles').upsert({
        'id': userId,
        'full_name': account.fullName,
        'email': account.email,
        'phone': account.phone,
        'address': account.address,
        'preferred_language': account.preferredLanguage,
        'caregiver_pin': account.caregiverPin,
      });
    } catch (e) {
      debugPrint('Supabase upsertCaregiverProfile skipped: $e');
    }
  }

  Future<String?> uploadImage({
    required String bucket,
    required String localPath,
    required String fileName,
  }) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null || kIsWeb) return null;
    try {
      final file = File(localPath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      final storagePath = '$userId/$fileName';
      await client.storage.from(bucket).uploadBinary(
            storagePath,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );
      // Both buckets are private and scoped to the authenticated user's folder.
      return await client.storage
          .from(bucket)
          .createSignedUrl(storagePath, 60 * 60 * 24 * 365);
    } catch (e) {
      debugPrint('Supabase uploadImage skipped: $e');
      return null;
    }
  }

  Future<SupabaseHydrationData?> fetchCaregiverSnapshot() async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return null;

    try {
      CaregiverAccount? caregiver;
      final profileRow = await client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (profileRow != null) {
        caregiver = CaregiverAccount.fromJson(Map<String, dynamic>.from(profileRow));
      }

      final childRows = await client
          .from('child_profiles')
          .select()
          .eq('caregiver_id', userId)
          .order('created_at', ascending: true);
      final children = (childRows as List)
          .map((r) => ChildProfile.fromJson(Map<String, dynamic>.from(r as Map)))
          .toList();

      if (children.isEmpty) {
        return SupabaseHydrationData(caregiver: caregiver);
      }

      final activeChildId = children.first.id;

      final aacRows = await client
          .from('aac_cards')
          .select()
          .eq('child_id', activeChildId)
          .order('sort_order', ascending: true);
      final customCards = (aacRows as List)
          .map((r) => AacCard.fromJson(Map<String, dynamic>.from(r as Map)))
          .toList();

      VisualRoutine? routine;
      final routineRows = await client
          .from('routines')
          .select()
          .eq('child_id', activeChildId)
          .order('created_at', ascending: true)
          .limit(1);
      if ((routineRows as List).isNotEmpty) {
        final rMap = Map<String, dynamic>.from(routineRows.first as Map);
        final taskRows = await client
            .from('routine_tasks')
            .select()
            .eq('routine_id', rMap['id'].toString())
            .order('sort_order', ascending: true);
        rMap['tasks'] = taskRows;
        routine = VisualRoutine.fromJson(rMap);
      }

      final moodRows = await client
          .from('mood_incident_logs')
          .select()
          .eq('child_id', activeChildId)
          .order('created_at', ascending: false)
          .limit(50);
      final moodLogs = (moodRows as List)
          .map((r) => MoodEntry.fromJson(Map<String, dynamic>.from(r as Map)))
          .toList();

      final progressRows = await client
          .from('social_training_progress')
          .select('scenario_id')
          .eq('child_id', activeChildId)
          .eq('is_completed', true);
      final completedIds = (progressRows as List)
          .map((r) => (r as Map)['scenario_id'].toString())
          .toSet();

      return SupabaseHydrationData(
        caregiver: caregiver,
        children: children,
        customAacCards: customCards,
        routine: routine,
        moodLogs: moodLogs,
        completedScenarioIds: completedIds,
      );
    } catch (e) {
      debugPrint('Supabase fetchCaregiverSnapshot skipped: $e');
      return null;
    }
  }

  Future<void> upsertChildProfile(ChildProfile child) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) return;
    try {
      final data = child.toJson()..['caregiver_id'] = userId;
      await client.from('child_profiles').upsert(data);
    } catch (e) {
      debugPrint('Supabase upsertChildProfile skipped: $e');
    }
  }

  Future<void> upsertAacCard(AacCard card, String childId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      final data = card.toJson()..['child_id'] = childId;
      await client.from('aac_cards').upsert(data);
    } catch (e) {
      debugPrint('Supabase upsertAacCard skipped: $e');
    }
  }

  Future<void> deleteAacCard(String cardId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('aac_cards').delete().eq('id', cardId);
    } catch (e) {
      debugPrint('Supabase deleteAacCard skipped: $e');
    }
  }

  Future<void> upsertRoutine(VisualRoutine routine, String childId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('routines').upsert({
        'id': routine.id,
        'child_id': childId,
        'title': routine.title,
        'days_of_week': routine.daysOfWeek,
        'alert_mode': routine.alertMode,
      });
      for (var i = 0; i < routine.tasks.length; i++) {
        final task = routine.tasks[i];
        await client.from('routine_tasks').upsert({
          'id': task.id,
          'routine_id': routine.id,
          'title': task.title,
          'icon_name': task.iconName,
          'duration_minutes': task.durationMinutes,
          'scheduled_time': task.scheduledTime,
          'reminder_enabled': task.reminderEnabled,
          'is_completed': task.isCompleted,
          'completed_at': task.completedAt?.toIso8601String(),
          'reward_stars': task.rewardStars,
          'sort_order': i,
          'steps': task.steps.map((s) => s.toJson()).toList(),
        });
      }
    } catch (e) {
      debugPrint('Supabase upsertRoutine skipped: $e');
    }
  }

  Future<void> insertMoodLog(MoodEntry entry, String childId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      final data = entry.toJson()..['child_id'] = childId;
      await client.from('mood_incident_logs').insert(data);
    } catch (e) {
      debugPrint('Supabase insertMoodLog skipped: $e');
    }
  }

  Future<void> upsertSocialProgress(
    String childId,
    String scenarioId,
    int stars,
  ) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('social_training_progress').upsert({
        'child_id': childId,
        'scenario_id': scenarioId,
        'is_completed': true,
        'stars_earned': stars,
        'last_practiced_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Supabase upsertSocialProgress skipped: $e');
    }
  }
}
