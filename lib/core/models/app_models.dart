import 'package:material_ui/material_ui.dart';

enum UserPortal { splash, caregiver, child }

enum AacCategory {
  basicNeeds('basic_needs', 'Basic Needs', Icons.accessibility_new_rounded),
  feelings('feelings', 'Feelings & Emotions', Icons.mood_rounded),
  foodDrink('food_drink', 'Food & Drinks', Icons.restaurant_rounded),
  places('places', 'Places & Outings', Icons.park_rounded),
  people('people', 'People & Family', Icons.diversity_1_rounded),
  funToys('fun_toys', 'Fun & Toys', Icons.toys_rounded),
  custom('custom', 'My Custom Cards', Icons.add_photo_alternate_rounded);

  const AacCategory(this.dbValue, this.label, this.icon);
  final String dbValue;
  final String label;
  final IconData icon;

  static AacCategory fromDb(String value) {
    return AacCategory.values.firstWhere(
      (c) => c.dbValue == value,
      orElse: () => AacCategory.basicNeeds,
    );
  }
}

enum MoodType {
  happyCalm('happy_calm', 'Happy / Calm', 'My body feels steady and peaceful', Icons.sentiment_very_satisfied_rounded),
  energeticSilly('energetic_silly', 'Energetic / Silly', 'Lots of wiggles and energy', Icons.sentiment_satisfied_alt_rounded),
  sadTired('sad_tired', 'Sad / Tired', 'Low energy or needing comfort', Icons.sentiment_dissatisfied_rounded),
  overwhelmedAnxious('overwhelmed_anxious', 'Overwhelmed / Anxious', 'Too loud, too bright, or too fast', Icons.sentiment_neutral_rounded),
  angryMad('angry_mad', 'Angry / Mad', 'Feeling frustrated and need space', Icons.sentiment_very_dissatisfied_rounded);

  const MoodType(this.dbValue, this.title, this.subtitle, this.icon);
  final String dbValue;
  final String title;
  final String subtitle;
  final IconData icon;

  static MoodType fromDb(String value) {
    return MoodType.values.firstWhere(
      (m) => m.dbValue == value,
      orElse: () => MoodType.happyCalm,
    );
  }
}

class CaregiverAccount {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String preferredLanguage; // 'en' or 'ur'
  final String caregiverPin;

  const CaregiverAccount({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '(555) 234-8910',
    this.address = '',
    this.preferredLanguage = 'en',
    this.caregiverPin = '1234',
  });

  CaregiverAccount copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? preferredLanguage,
    String? caregiverPin,
  }) {
    return CaregiverAccount(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      caregiverPin: caregiverPin ?? this.caregiverPin,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'address': address,
        'preferred_language': preferredLanguage,
        'caregiver_pin': caregiverPin,
      };

  factory CaregiverAccount.fromJson(Map<String, dynamic> json) => CaregiverAccount(
        id: json['id']?.toString() ?? 'local-caregiver',
        fullName: json['full_name']?.toString() ?? 'Elena Carter',
        email: json['email']?.toString() ?? 'elena.carter@family.org',
        phone: json['phone']?.toString() ?? '(555) 234-8910',
        address: json['address']?.toString() ?? '',
        preferredLanguage: json['preferred_language']?.toString() ?? 'en',
        caregiverPin: json['caregiver_pin']?.toString() ?? '1234',
      );
}

class ChildProfile {
  final String id;
  final String caregiverId;
  final String name;
  final int age;
  final String avatarKey; // 'bear', 'star', 'train', 'flower'
  final String? avatarPath;
  final List<String> visualLoginSequence;
  final String communicationLevel;
  final String communicationNeeds;
  final String soundSensitivity; // 'low', 'medium', 'high'
  final int visualContrast; // 1..5
  final int motionTolerance; // 1..3
  final List<String> dietaryPreferences;
  final List<String> sensitivities;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final double fontScale;
  final bool highContrast;
  final double ttsRate;
  final bool reduceMotion;
  final bool muteSfx;
  final bool preferTextInterface;
  final int rewardStars;

  const ChildProfile({
    required this.id,
    required this.caregiverId,
    required this.name,
    this.age = 7,
    this.avatarKey = 'bear',
    this.avatarPath,
    this.visualLoginSequence = const ['circle', 'triangle', 'star'],
    this.communicationLevel = 'AAC Visual Board (3x4 Grid)',
    this.communicationNeeds = 'Visual AAC supports & gentle TTS',
    this.soundSensitivity = 'high',
    this.visualContrast = 3,
    this.motionTolerance = 1,
    this.dietaryPreferences = const ['Apple Slices', 'Gluten-Free', 'Cool Water'],
    this.sensitivities = const ['Loud noises', 'Bright lights', 'Sudden transitions'],
    this.emergencyContactName = 'Elena Carter (Mother)',
    this.emergencyContactPhone = '(555) 234-8910',
    this.fontScale = 1.0,
    this.highContrast = false,
    this.ttsRate = 0.48,
    this.reduceMotion = true,
    this.muteSfx = false,
    this.preferTextInterface = false,
    this.rewardStars = 3,
  });

  ChildProfile copyWith({
    String? name,
    int? age,
    String? avatarKey,
    String? avatarPath,
    List<String>? visualLoginSequence,
    String? communicationLevel,
    String? communicationNeeds,
    String? soundSensitivity,
    int? visualContrast,
    int? motionTolerance,
    List<String>? dietaryPreferences,
    List<String>? sensitivities,
    String? emergencyContactName,
    String? emergencyContactPhone,
    double? fontScale,
    bool? highContrast,
    double? ttsRate,
    bool? reduceMotion,
    bool? muteSfx,
    bool? preferTextInterface,
    int? rewardStars,
  }) {
    return ChildProfile(
      id: id,
      caregiverId: caregiverId,
      name: name ?? this.name,
      age: age ?? this.age,
      avatarKey: avatarKey ?? this.avatarKey,
      avatarPath: avatarPath ?? this.avatarPath,
      visualLoginSequence: visualLoginSequence ?? this.visualLoginSequence,
      communicationLevel: communicationLevel ?? this.communicationLevel,
      communicationNeeds: communicationNeeds ?? this.communicationNeeds,
      soundSensitivity: soundSensitivity ?? this.soundSensitivity,
      visualContrast: visualContrast ?? this.visualContrast,
      motionTolerance: motionTolerance ?? this.motionTolerance,
      dietaryPreferences: dietaryPreferences ?? this.dietaryPreferences,
      sensitivities: sensitivities ?? this.sensitivities,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      fontScale: fontScale ?? this.fontScale,
      highContrast: highContrast ?? this.highContrast,
      ttsRate: ttsRate ?? this.ttsRate,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      muteSfx: muteSfx ?? this.muteSfx,
      preferTextInterface: preferTextInterface ?? this.preferTextInterface,
      rewardStars: rewardStars ?? this.rewardStars,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'caregiver_id': caregiverId,
        'name': name,
        'age': age,
        'avatar_key': avatarKey,
        'avatar_url': avatarPath,
        'visual_login_sequence': visualLoginSequence,
        'communication_level': communicationLevel,
        'communication_needs': communicationNeeds,
        'sound_sensitivity': soundSensitivity,
        'visual_contrast': visualContrast,
        'motion_tolerance': motionTolerance,
        'dietary_preferences': dietaryPreferences,
        'sensitivities': sensitivities,
        'emergency_contact_name': emergencyContactName,
        'emergency_contact_phone': emergencyContactPhone,
        'font_scale': fontScale,
        'high_contrast': highContrast,
        'tts_rate': ttsRate,
        'reduce_motion': reduceMotion,
        'mute_sfx': muteSfx,
        'prefer_text_interface': preferTextInterface,
        'reward_stars': rewardStars,
      };

  factory ChildProfile.fromJson(Map<String, dynamic> json) => ChildProfile(
        id: json['id']?.toString() ?? 'child-leo',
        caregiverId: json['caregiver_id']?.toString() ?? 'local-caregiver',
        name: json['name']?.toString() ?? 'Leo',
        age: (json['age'] as num?)?.toInt() ?? 7,
        avatarKey: json['avatar_key']?.toString() ?? 'bear',
        avatarPath: json['avatar_url']?.toString(),
        visualLoginSequence: (json['visual_login_sequence'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const ['circle', 'triangle', 'star'],
        communicationLevel:
            json['communication_level']?.toString() ?? 'AAC Visual Board (3x4 Grid)',
        communicationNeeds:
            json['communication_needs']?.toString() ?? 'Visual AAC supports & gentle TTS',
        soundSensitivity: json['sound_sensitivity']?.toString() ?? 'high',
        visualContrast: (json['visual_contrast'] as num?)?.toInt() ?? 3,
        motionTolerance: (json['motion_tolerance'] as num?)?.toInt() ?? 1,
        dietaryPreferences: (json['dietary_preferences'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const ['Apple Slices', 'Gluten-Free', 'Cool Water'],
        sensitivities: (json['sensitivities'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const ['Loud noises', 'Bright lights'],
        emergencyContactName:
            json['emergency_contact_name']?.toString() ?? 'Elena Carter (Mother)',
        emergencyContactPhone:
            json['emergency_contact_phone']?.toString() ?? '(555) 234-8910',
        fontScale: (json['font_scale'] as num?)?.toDouble() ?? 1.0,
        highContrast: json['high_contrast'] as bool? ?? false,
        ttsRate: (json['tts_rate'] as num?)?.toDouble() ?? 0.48,
        reduceMotion: json['reduce_motion'] as bool? ?? true,
        muteSfx: json['mute_sfx'] as bool? ?? false,
        preferTextInterface: json['prefer_text_interface'] as bool? ?? false,
        rewardStars: (json['reward_stars'] as num?)?.toInt() ?? 3,
      );
}

class AacCard {
  final String id;
  final AacCategory category;
  final String label;
  final String ttsPhrase;
  final String iconName;
  final String? imagePath;
  final bool isCustom;
  final int sortOrder;

  const AacCard({
    required this.id,
    required this.category,
    required this.label,
    required this.ttsPhrase,
    required this.iconName,
    this.imagePath,
    this.isCustom = false,
    this.sortOrder = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.dbValue,
        'label': label,
        'tts_phrase': ttsPhrase,
        'icon_name': iconName,
        'image_url': imagePath,
        'is_custom': isCustom,
        'sort_order': sortOrder,
      };

  factory AacCard.fromJson(Map<String, dynamic> json) => AacCard(
        id: json['id']?.toString() ?? '',
        category: AacCategory.fromDb(json['category']?.toString() ?? 'basic_needs'),
        label: json['label']?.toString() ?? '',
        ttsPhrase: json['tts_phrase']?.toString() ?? json['label']?.toString() ?? '',
        iconName: json['icon_name']?.toString() ?? 'chat_bubble',
        imagePath: json['image_url']?.toString(),
        isCustom: json['is_custom'] as bool? ?? false,
        sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      );
}

class TaskStep {
  final String title;
  final String instruction;
  final String? imageAsset;
  final String shortAction;

  const TaskStep({
    required this.title,
    required this.instruction,
    this.imageAsset,
    this.shortAction = 'Next',
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'instruction': instruction,
        'image_asset': imageAsset,
        'short_action': shortAction,
      };

  factory TaskStep.fromJson(Map<String, dynamic> json) => TaskStep(
        title: json['title']?.toString() ?? '',
        instruction: json['instruction']?.toString() ?? '',
        imageAsset: json['image_asset']?.toString(),
        shortAction: json['short_action']?.toString() ?? 'Next',
      );
}

class RoutineTask {
  final String id;
  final String title;
  final String iconName;
  final int durationMinutes;
  final String scheduledTime;
  final bool reminderEnabled;
  final bool isCompleted;
  final DateTime? completedAt;
  final int rewardStars;
  final List<TaskStep> steps;

  const RoutineTask({
    required this.id,
    required this.title,
    required this.iconName,
    this.durationMinutes = 5,
    this.scheduledTime = '08:00 AM',
    this.reminderEnabled = true,
    this.isCompleted = false,
    this.completedAt,
    this.rewardStars = 3,
    this.steps = const [],
  });

  RoutineTask copyWith({
    String? title,
    String? iconName,
    int? durationMinutes,
    String? scheduledTime,
    bool? reminderEnabled,
    bool? isCompleted,
    DateTime? completedAt,
    int? rewardStars,
    List<TaskStep>? steps,
  }) {
    return RoutineTask(
      id: id,
      title: title ?? this.title,
      iconName: iconName ?? this.iconName,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      rewardStars: rewardStars ?? this.rewardStars,
      steps: steps ?? this.steps,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'icon_name': iconName,
        'duration_minutes': durationMinutes,
        'scheduled_time': scheduledTime,
        'reminder_enabled': reminderEnabled,
        'is_completed': isCompleted,
        'completed_at': completedAt?.toIso8601String(),
        'reward_stars': rewardStars,
        'steps': steps.map((s) => s.toJson()).toList(),
      };

  factory RoutineTask.fromJson(Map<String, dynamic> json) => RoutineTask(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        iconName: json['icon_name']?.toString() ?? 'task_alt',
        durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 5,
        scheduledTime: json['scheduled_time']?.toString() ?? '08:00 AM',
        reminderEnabled: json['reminder_enabled'] as bool? ?? true,
        isCompleted: json['is_completed'] as bool? ?? false,
        completedAt: json['completed_at'] != null
            ? DateTime.tryParse(json['completed_at'].toString())
            : null,
        rewardStars: (json['reward_stars'] as num?)?.toInt() ?? 3,
        steps: (json['steps'] as List?)
                ?.map((e) => TaskStep.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}

class VisualRoutine {
  final String id;
  final String title;
  final List<String> daysOfWeek;
  final String alertMode; // 'gentle_chime' | 'haptic_only'
  final List<RoutineTask> tasks;

  const VisualRoutine({
    required this.id,
    required this.title,
    this.daysOfWeek = const ['M', 'T', 'W', 'T2', 'F'],
    this.alertMode = 'gentle_chime',
    required this.tasks,
  });

  VisualRoutine copyWith({
    String? title,
    List<String>? daysOfWeek,
    String? alertMode,
    List<RoutineTask>? tasks,
  }) {
    return VisualRoutine(
      id: id,
      title: title ?? this.title,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      alertMode: alertMode ?? this.alertMode,
      tasks: tasks ?? this.tasks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'days_of_week': daysOfWeek,
        'alert_mode': alertMode,
        'tasks': tasks.map((t) => t.toJson()).toList(),
      };

  factory VisualRoutine.fromJson(Map<String, dynamic> json) => VisualRoutine(
        id: json['id']?.toString() ?? 'morning-routine',
        title: json['title']?.toString() ?? 'Morning Routine',
        daysOfWeek: (json['days_of_week'] as List?)?.map((e) => e.toString()).toList() ??
            const ['M', 'T', 'W', 'T2', 'F'],
        alertMode: json['alert_mode']?.toString() ?? 'gentle_chime',
        tasks: (json['tasks'] as List?)
                ?.map((e) => RoutineTask.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}

class MoodEntry {
  final String id;
  final MoodType mood;
  final String triggerTitle;
  final String copingStrategy;
  final String notes;
  final String loggedBy;
  final DateTime createdAt;

  const MoodEntry({
    required this.id,
    required this.mood,
    required this.triggerTitle,
    this.copingStrategy = '',
    this.notes = '',
    this.loggedBy = 'child',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'mood': mood.dbValue,
        'trigger_title': triggerTitle,
        'coping_strategy': copingStrategy,
        'notes': notes,
        'logged_by': loggedBy,
        'created_at': createdAt.toIso8601String(),
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id']?.toString() ?? '',
        mood: MoodType.fromDb(json['mood']?.toString() ?? 'happy_calm'),
        triggerTitle: json['trigger_title']?.toString() ?? '',
        copingStrategy: json['coping_strategy']?.toString() ?? '',
        notes: json['notes']?.toString() ?? '',
        loggedBy: json['logged_by']?.toString() ?? 'child',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}

class ScenarioOption {
  final String id;
  final String label;
  final String hint;
  final bool isPositive;
  final String feedback;
  final String iconName;

  const ScenarioOption({
    required this.id,
    required this.label,
    required this.hint,
    required this.isPositive,
    required this.feedback,
    this.iconName = 'handshake',
  });
}

class SocialScenario {
  final String id;
  final String title;
  final String subtitle;
  final int durationMinutes;
  final String iconName;
  final String prompt;
  final List<ScenarioOption> options;
  final bool isCompleted;

  const SocialScenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationMinutes,
    required this.iconName,
    required this.prompt,
    required this.options,
    this.isCompleted = false,
  });

  SocialScenario copyWith({bool? isCompleted}) => SocialScenario(
        id: id,
        title: title,
        subtitle: subtitle,
        durationMinutes: durationMinutes,
        iconName: iconName,
        prompt: prompt,
        options: options,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}

class AmbientTrack {
  final String id;
  final String title;
  final String subtitle;
  final String assetPath;
  final String iconName;

  const AmbientTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.iconName,
  });
}

class GuidanceResource {
  final String id;
  final String title;
  final String summary;
  final String language; // 'en' or 'ur'
  final String url;
  final String durationLabel;

  const GuidanceResource({
    required this.id,
    required this.title,
    required this.summary,
    required this.language,
    required this.url,
    required this.durationLabel,
  });
}

class FaqItem {
  final String question;
  final String answer;

  const FaqItem({required this.question, required this.answer});
}
