import 'package:uuid/uuid.dart';

import '../models/app_models.dart';

class DefaultSeedData {
  DefaultSeedData._();

  static const Uuid _uuid = Uuid();

  static const CaregiverAccount defaultCaregiver = CaregiverAccount(
    id: 'local-caregiver',
    fullName: 'Elena Carter',
    email: 'elena.carter@family.org',
    phone: '(555) 234-8910',
    address: '142 Willow Creek Rd',
    preferredLanguage: 'en',
    caregiverPin: '1234',
  );

  static final List<ChildProfile> defaultChildren = [
    const ChildProfile(
      id: 'child-leo',
      caregiverId: 'local-caregiver',
      name: 'Leo',
      age: 7,
      avatarKey: 'bear',
      avatarPath: 'assets/images/avatar_bear.png',
      visualLoginSequence: ['circle', 'triangle', 'star'],
      communicationLevel: 'AAC Visual Board (3x4 Grid)',
      communicationNeeds: 'Visual AAC supports & gentle TTS',
      soundSensitivity: 'high',
      visualContrast: 3,
      motionTolerance: 1,
      dietaryPreferences: ['Apple Slices', 'Gluten-Free', 'Cool Water'],
      sensitivities: ['Loud vacuum/blender noises', 'Bright glare', 'Sudden changes'],
      emergencyContactName: 'Elena Carter (Mother)',
      emergencyContactPhone: '(555) 234-8910',
      rewardStars: 3,
    ),
    const ChildProfile(
      id: 'child-maya',
      caregiverId: 'local-caregiver',
      name: 'Maya',
      age: 6,
      avatarKey: 'star',
      visualLoginSequence: ['star', 'circle', 'triangle'],
      communicationLevel: 'Early Phrase Builder',
      communicationNeeds: 'Picture cards with slow voice output',
      soundSensitivity: 'medium',
      sensitivities: ['Crowded rooms'],
      rewardStars: 5,
    ),
    const ChildProfile(
      id: 'child-sam',
      caregiverId: 'local-caregiver',
      name: 'Sam',
      age: 9,
      avatarKey: 'train',
      visualLoginSequence: ['triangle', 'star', 'circle'],
      communicationLevel: 'Visual Schedule & Social Stories',
      communicationNeeds: 'Routine timers and transition cues',
      soundSensitivity: 'low',
      sensitivities: ['Scratchy tags', 'Waiting in lines'],
      rewardStars: 4,
    ),
    const ChildProfile(
      id: 'child-chloe',
      caregiverId: 'local-caregiver',
      name: 'Chloe',
      age: 5,
      avatarKey: 'flower',
      visualLoginSequence: ['circle', 'star', 'triangle'],
      communicationLevel: 'Single-Tap Picture Cards',
      communicationNeeds: 'Large high-contrast symbols',
      soundSensitivity: 'high',
      sensitivities: ['Hand dryers', 'Unexpected alarms'],
      rewardStars: 2,
    ),
  ];

  static const List<AacCard> defaultAacCards = [
    // Basic Needs (Main 3x4 board)
    AacCard(id: 'aac-1', category: AacCategory.basicNeeds, label: 'I want', ttsPhrase: 'I want', iconName: 'pan_tool', sortOrder: 1),
    AacCard(id: 'aac-2', category: AacCategory.basicNeeds, label: 'Help', ttsPhrase: 'Please help me', iconName: 'support', sortOrder: 2),
    AacCard(id: 'aac-3', category: AacCategory.basicNeeds, label: 'Yes', ttsPhrase: 'Yes', iconName: 'check_circle', sortOrder: 3),
    AacCard(id: 'aac-4', category: AacCategory.basicNeeds, label: 'No', ttsPhrase: 'No, thank you', iconName: 'cancel', sortOrder: 4),
    AacCard(id: 'aac-5', category: AacCategory.basicNeeds, label: 'Drink', ttsPhrase: 'I want a drink', iconName: 'local_drink', sortOrder: 5),
    AacCard(id: 'aac-6', category: AacCategory.basicNeeds, label: 'Food', ttsPhrase: 'I want food', iconName: 'restaurant', sortOrder: 6),
    AacCard(id: 'aac-7', category: AacCategory.basicNeeds, label: 'Bathroom', ttsPhrase: 'I need the bathroom', iconName: 'wc', sortOrder: 7),
    AacCard(id: 'aac-8', category: AacCategory.basicNeeds, label: 'Tired', ttsPhrase: 'I feel tired', iconName: 'bedtime', sortOrder: 8),
    AacCard(id: 'aac-9', category: AacCategory.basicNeeds, label: 'Pain', ttsPhrase: 'Something hurts', iconName: 'healing', sortOrder: 9),
    AacCard(id: 'aac-10', category: AacCategory.basicNeeds, label: 'Play', ttsPhrase: 'I want to play', iconName: 'toys', sortOrder: 10),
    AacCard(id: 'aac-11', category: AacCategory.basicNeeds, label: 'Go outside', ttsPhrase: 'I want to go outside', iconName: 'park', sortOrder: 11),
    AacCard(id: 'aac-12', category: AacCategory.basicNeeds, label: 'All done', ttsPhrase: 'I am all done', iconName: 'task_alt', sortOrder: 12),

    // Food & Drink
    AacCard(id: 'aac-f1', category: AacCategory.foodDrink, label: 'Water', ttsPhrase: 'Water', iconName: 'water_drop', sortOrder: 1),
    AacCard(id: 'aac-f2', category: AacCategory.foodDrink, label: 'Milk', ttsPhrase: 'Milk', iconName: 'local_drink', sortOrder: 2),
    AacCard(id: 'aac-f3', category: AacCategory.foodDrink, label: 'Juice', ttsPhrase: 'Juice', iconName: 'local_bar', sortOrder: 3),
    AacCard(id: 'aac-f4', category: AacCategory.foodDrink, label: 'Apple', ttsPhrase: 'Apple slices', iconName: 'nutrition', sortOrder: 4),
    AacCard(id: 'aac-f5', category: AacCategory.foodDrink, label: 'Bread', ttsPhrase: 'Bread', iconName: 'bakery_dining', sortOrder: 5),
    AacCard(id: 'aac-f6', category: AacCategory.foodDrink, label: 'Warm meal', ttsPhrase: 'Warm meal', iconName: 'ramen_dining', sortOrder: 6),
    AacCard(id: 'aac-f7', category: AacCategory.foodDrink, label: 'Snack', ttsPhrase: 'Snack', iconName: 'cookie', sortOrder: 7),
    AacCard(id: 'aac-f8', category: AacCategory.foodDrink, label: 'More', ttsPhrase: 'More please', iconName: 'add_circle', sortOrder: 8),
    AacCard(id: 'aac-f9', category: AacCategory.foodDrink, label: 'All done', ttsPhrase: 'All done eating', iconName: 'task_alt', sortOrder: 9),

    // Feelings
    AacCard(id: 'aac-e1', category: AacCategory.feelings, label: 'Happy', ttsPhrase: 'I feel happy', iconName: 'sentiment_very_satisfied', sortOrder: 1),
    AacCard(id: 'aac-e2', category: AacCategory.feelings, label: 'Calm', ttsPhrase: 'I feel calm', iconName: 'spa', sortOrder: 2),
    AacCard(id: 'aac-e3', category: AacCategory.feelings, label: 'Sad', ttsPhrase: 'I feel sad', iconName: 'sentiment_dissatisfied', sortOrder: 3),
    AacCard(id: 'aac-e4', category: AacCategory.feelings, label: 'Too loud', ttsPhrase: 'It is too loud', iconName: 'hearing', sortOrder: 4),
    AacCard(id: 'aac-e5', category: AacCategory.feelings, label: 'Break please', ttsPhrase: 'I need a quiet break', iconName: 'bed', sortOrder: 5),
    AacCard(id: 'aac-e6', category: AacCategory.feelings, label: 'Hug', ttsPhrase: 'Can I have a hug', iconName: 'favorite', sortOrder: 6),

    // Places
    AacCard(id: 'aac-p1', category: AacCategory.places, label: 'Home', ttsPhrase: 'Go home', iconName: 'home', sortOrder: 1),
    AacCard(id: 'aac-p2', category: AacCategory.places, label: 'School', ttsPhrase: 'School', iconName: 'school', sortOrder: 2),
    AacCard(id: 'aac-p3', category: AacCategory.places, label: 'Park', ttsPhrase: 'Park', iconName: 'park', sortOrder: 3),
    AacCard(id: 'aac-p4', category: AacCategory.places, label: 'Calm Room', ttsPhrase: 'Quiet calm room', iconName: 'spa', sortOrder: 4),

    // People
    AacCard(id: 'aac-pe1', category: AacCategory.people, label: 'Mom', ttsPhrase: 'Mom', iconName: 'favorite', sortOrder: 1),
    AacCard(id: 'aac-pe2', category: AacCategory.people, label: 'Dad', ttsPhrase: 'Dad', iconName: 'face', sortOrder: 2),
    AacCard(id: 'aac-pe3', category: AacCategory.people, label: 'Teacher', ttsPhrase: 'Teacher', iconName: 'menu_book', sortOrder: 3),
    AacCard(id: 'aac-pe4', category: AacCategory.people, label: 'Therapist', ttsPhrase: 'Therapist', iconName: 'psychology', sortOrder: 4),

    // Fun & Toys
    AacCard(id: 'aac-t1', category: AacCategory.funToys, label: 'Blocks', ttsPhrase: 'Play with blocks', iconName: 'extension', sortOrder: 1),
    AacCard(id: 'aac-t2', category: AacCategory.funToys, label: 'Music', ttsPhrase: 'Listen to calm music', iconName: 'music_note', sortOrder: 2),
    AacCard(id: 'aac-t3', category: AacCategory.funToys, label: 'Drawing', ttsPhrase: 'Draw a picture', iconName: 'brush', sortOrder: 3),
    AacCard(id: 'aac-t4', category: AacCategory.funToys, label: 'Book', ttsPhrase: 'Read a book', iconName: 'menu_book', sortOrder: 4),
  ];

  /// Builds a fresh routine with unique UUIDs so every caregiver/child gets
  /// their own database rows (routines.id / routine_tasks.id are UUID PKs).
  static VisualRoutine defaultRoutine() {
    final now = DateTime.now();
    return VisualRoutine(
      id: _uuid.v4(),
      title: 'Morning Routine',
      daysOfWeek: const ['M', 'T', 'W', 'T2', 'F'],
      alertMode: 'gentle_chime',
      tasks: [
        RoutineTask(
          id: _uuid.v4(),
          title: 'Brush Teeth',
          iconName: 'dentistry',
          durationMinutes: 5,
          scheduledTime: '08:00 AM',
          isCompleted: true,
          completedAt: DateTime(now.year, now.month, now.day, 8, 15),
          rewardStars: 3,
          steps: const [
            TaskStep(title: 'Put toothpaste on brush', instruction: 'Squeeze a pea-sized dot onto your toothbrush.', shortAction: 'Paste'),
            TaskStep(title: 'Brush top and bottom', instruction: 'Brush gently in small circles for 2 minutes.', shortAction: 'Brush'),
            TaskStep(title: 'Rinse mouth', instruction: 'Swish cool water and spit into the sink.', shortAction: 'Rinse'),
          ],
        ),
        RoutineTask(
          id: _uuid.v4(),
          title: 'Eat Breakfast',
          iconName: 'bakery_dining',
          durationMinutes: 10,
          scheduledTime: '08:30 AM',
          isCompleted: false,
          rewardStars: 3,
          steps: [
            TaskStep(title: 'Sit at the table', instruction: 'Take a calm seat with your plate and water.', shortAction: 'Sit'),
            TaskStep(title: 'Eat slowly', instruction: 'Enjoy your apple slices and toast.', shortAction: 'Eat'),
            TaskStep(title: 'Drink cool water', instruction: 'Finish your glass of water.', shortAction: 'Drink'),
          ],
        ),
        RoutineTask(
          id: _uuid.v4(),
          title: 'Wash Hands',
          iconName: 'clean_hands',
          durationMinutes: 2,
          scheduledTime: '08:45 AM',
          isCompleted: false,
          rewardStars: 3,
          steps: [
            TaskStep(
              title: 'Wet Hands',
              instruction: 'Turn on lukewarm water and wet both hands.',
              imageAsset: 'assets/images/task_wash_hands.png',
              shortAction: 'Wet',
            ),
            TaskStep(
              title: 'Scrub with Soap',
              instruction: 'Rub your palms, backs of hands, and fingers with gentle soap for 20 seconds.',
              imageAsset: 'assets/images/task_wash_hands.png',
              shortAction: 'Scrub',
            ),
            TaskStep(
              title: 'Rinse Clean',
              instruction: 'Wash away all the soap bubbles with water.',
              imageAsset: 'assets/images/task_wash_hands.png',
              shortAction: 'Rinse',
            ),
            TaskStep(
              title: 'Dry Gently',
              instruction: 'Pat your hands dry with a soft towel.',
              imageAsset: 'assets/images/task_wash_hands.png',
              shortAction: 'Dry',
            ),
          ],
        ),
        RoutineTask(
          id: _uuid.v4(),
          title: 'Get Dressed',
          iconName: 'checkroom',
          durationMinutes: 8,
          scheduledTime: '09:00 AM',
          isCompleted: false,
          rewardStars: 3,
          steps: [
            TaskStep(title: 'Pick soft clothes', instruction: 'Put on your tag-free comfortable shirt and pants.', shortAction: 'Clothes'),
            TaskStep(title: 'Put on socks', instruction: 'Slide on your soft cotton socks.', shortAction: 'Socks'),
          ],
        ),
        RoutineTask(
          id: _uuid.v4(),
          title: 'Pack Backpack',
          iconName: 'backpack',
          durationMinutes: 5,
          scheduledTime: '09:15 AM',
          isCompleted: false,
          rewardStars: 3,
          steps: [
            TaskStep(title: 'Headphones & bottle', instruction: 'Place your noise-canceling headphones and water bottle inside.', shortAction: 'Pack'),
            TaskStep(title: 'Zip bag closed', instruction: 'Zip up your backpack and put it by the door.', shortAction: 'Zip'),
          ],
        ),
      ],
    );
  }

  static List<MoodEntry> defaultMoodLogs() {
    final now = DateTime.now();
    return [
      MoodEntry(
        id: 'log-1',
        mood: MoodType.overwhelmedAnxious,
        triggerTitle: 'Trigger: Loud vacuum sound',
        copingStrategy: 'Noise-canceling headphones + 3 deep breaths',
        notes: 'Used noise-canceling headphones and 3 deep breaths. Returned to calm in 6 minutes.',
        loggedBy: 'caregiver',
        createdAt: DateTime(now.year, now.month, now.day, 14, 10),
      ),
      MoodEntry(
        id: 'log-2',
        mood: MoodType.energeticSilly,
        triggerTitle: 'High energy before lunch',
        copingStrategy: 'Sensory stretch break',
        notes: 'Did 2 minutes of gentle wall pushes and felt steady.',
        loggedBy: 'child',
        createdAt: DateTime(now.year, now.month, now.day, 11, 15),
      ),
      MoodEntry(
        id: 'log-3',
        mood: MoodType.happyCalm,
        triggerTitle: 'Smooth morning transition',
        copingStrategy: 'Visual schedule checklist',
        notes: 'Completed Brush Teeth & Breakfast independently.',
        loggedBy: 'caregiver',
        createdAt: DateTime(now.year, now.month, now.day, 8, 0),
      ),
    ];
  }

  static const List<SocialScenario> defaultSocialScenarios = [
    SocialScenario(
      id: 'sc-1',
      title: 'Saying Hello & Making Eye Contact',
      subtitle: '3 min • Greeting friends calmly',
      durationMinutes: 3,
      iconName: 'waving_hand',
      prompt: 'Your friend Maya walks up to you in the morning and smiles. What is a calm, friendly way to respond?',
      isCompleted: true,
      options: [
        ScenarioOption(
          id: 'a',
          label: 'Wave gently and say Hello Maya',
          hint: 'Kind & friendly choice',
          isPositive: true,
          feedback: 'Wonderful! Waving or tapping Hello makes friends feel welcome.',
          iconName: 'waving_hand',
        ),
        ScenarioOption(
          id: 'b',
          label: 'Turn away without waving',
          hint: 'May confuse your friend',
          isPositive: false,
          feedback: 'It is okay if talking feels hard! A gentle wave or tapping Hello on your AAC board is a great choice.',
          iconName: 'block',
        ),
      ],
    ),
    SocialScenario(
      id: 'sc-2',
      title: 'Taking Turns Playing Games',
      subtitle: '4 min • Up Next',
      durationMinutes: 4,
      iconName: 'extension',
      prompt: 'You and Sam are building a tall tower with blocks. Sam asks if he can place the next blue block. What should you do?',
      isCompleted: false,
      options: [
        ScenarioOption(
          id: 'a',
          label: 'Share the block and take turns',
          hint: 'Kind & friendly choice',
          isPositive: true,
          feedback: 'Wonderful! Taking turns lets both friends build together.',
          iconName: 'handshake',
        ),
        ScenarioOption(
          id: 'b',
          label: 'Hide the block and turn away',
          hint: 'Stops the game',
          isPositive: false,
          feedback: 'Let us try the friendly choice. When we take turns, everyone gets to enjoy building together.',
          iconName: 'block',
        ),
      ],
    ),
    SocialScenario(
      id: 'sc-3',
      title: 'When Plans Change Suddenly',
      subtitle: '3 min • Flexible thinking',
      durationMinutes: 3,
      iconName: 'alt_route',
      prompt: 'It started raining so outdoor play is moved inside today. You feel upset. What can help right now?',
      isCompleted: false,
      options: [
        ScenarioOption(
          id: 'a',
          label: 'Take 3 slow breaths and pick an indoor game',
          hint: 'Calm & flexible choice',
          isPositive: true,
          feedback: 'Great job staying steady! Breathing helps our body adjust when plans change.',
          iconName: 'air',
        ),
        ScenarioOption(
          id: 'b',
          label: 'Throw toys on the floor',
          hint: 'Unsafe choice',
          isPositive: false,
          feedback: 'Changes can feel hard. You can open Calm Corner or tell your caregiver you need a pause.',
          iconName: 'block',
        ),
      ],
    ),
    SocialScenario(
      id: 'sc-4',
      title: 'Understanding Personal Space',
      subtitle: '4 min • Comfortable boundaries',
      durationMinutes: 4,
      iconName: 'social_distance',
      prompt: 'You want to show your teacher a drawing. How close should you stand?',
      isCompleted: true,
      options: [
        ScenarioOption(
          id: 'a',
          label: 'Stand an arm-length away and show the picture',
          hint: 'Respects personal space',
          isPositive: true,
          feedback: 'Awesome! Standing an arm-length away keeps everyone comfortable.',
          iconName: 'social_distance',
        ),
        ScenarioOption(
          id: 'b',
          label: 'Stand right against their face',
          hint: 'Too close',
          isPositive: false,
          feedback: 'Giving one arm-length of space helps others see your drawing clearly and comfortably.',
          iconName: 'block',
        ),
      ],
    ),
  ];

  static const List<AmbientTrack> defaultAmbientTracks = [
    AmbientTrack(
      id: 'sound-rain',
      title: 'Gentle Rain',
      subtitle: 'Soft window patter',
      assetPath: 'audio/gentle_rain.wav',
      iconName: 'rainy',
    ),
    AmbientTrack(
      id: 'sound-ocean',
      title: 'Ocean Breeze',
      subtitle: 'Slow coastal waves',
      assetPath: 'audio/ocean_breeze.wav',
      iconName: 'waves',
    ),
    AmbientTrack(
      id: 'sound-pink',
      title: 'Pink Noise',
      subtitle: 'Warm steady frequency',
      assetPath: 'audio/pink_noise.wav',
      iconName: 'graphic_eq',
    ),
    AmbientTrack(
      id: 'sound-fan',
      title: 'Humming Fan',
      subtitle: 'Low room hum',
      assetPath: 'audio/humming_fan.wav',
      iconName: 'mode_fan',
    ),
  ];

  static const List<GuidanceResource> defaultGuidance = [
    GuidanceResource(
      id: 'g-1',
      title: 'Supporting Sensory Overload at Home',
      summary: 'How to recognize early sensory signs, dim harsh lighting, and guide your child to the Calm Corner without overwhelm.',
      language: 'en',
      url: 'https://www.autismspeaks.org/',
      durationLabel: '5 min read',
    ),
    GuidanceResource(
      id: 'g-2',
      title: 'Building Predictable Visual Routines',
      summary: 'Step-by-step advice for creating morning and bedtime routines with gentle transitions and positive reinforcement.',
      language: 'en',
      url: 'https://www.hopebridge.com/what-is-autism/',
      durationLabel: '4 min read',
    ),
    GuidanceResource(
      id: 'g-3',
      title: 'Using AAC Boards Every Day',
      summary: 'Tips for modeling core words like "I want", "Help", and "All done" during meals and playtime.',
      language: 'en',
      url: 'https://www.autism-society.org/',
      durationLabel: '6 min read',
    ),
    GuidanceResource(
      id: 'g-ur-1',
      title: 'حسی دباؤ میں بچے کی مدد کیسے کریں',
      summary: 'گھر میں پرسکون گوشہ بنانے، تیز آوازوں کو کم کرنے اور گہری سانس کی مشقوں کے ذریعے بچے کو پرسکون رکھنے کے عملی طریقے۔',
      language: 'ur',
      url: 'https://www.autismspeaks.org/',
      durationLabel: '۵ منٹ مطالعہ',
    ),
    GuidanceResource(
      id: 'g-ur-2',
      title: 'بصری شیڈول اور روزمرہ روٹین کی اہمیت',
      summary: 'صبح اور رات کے کاموں کو آسان تصویری مراحل میں تقسیم کر کے بچے میں خود اعتمادی پیدا کریں۔',
      language: 'ur',
      url: 'https://www.hopebridge.com/what-is-autism/',
      durationLabel: '۴ منٹ مطالعہ',
    ),
  ];

  static const List<FaqItem> defaultFaqs = [
    FaqItem(
      question: '1. What are common signs of Autism?',
      answer: 'Autism affects social communication, sensory processing, and patterns of interest or routine. Every child on the spectrum has unique strengths and sensory preferences.',
    ),
    FaqItem(
      question: '2. How does AAC help my child?',
      answer: 'Augmentative and Alternative Communication (AAC) gives non-speaking or minimally speaking children a reliable voice through picture cards and speech output—and research shows it supports spoken language development.',
    ),
    FaqItem(
      question: '3. How can I support sensory overload at home?',
      answer: 'Offer predictable visual schedules, reduce sudden loud noises or bright glare, keep headphones or a weighted blanket nearby, and practice Calm Corner breathing when calm.',
    ),
    FaqItem(
      question: '4. Can I share logs with our therapist?',
      answer: 'Yes. Open Mood & Incident Log from the Caregiver Dashboard to review triggers, coping tools used, and export a therapist summary.',
    ),
  ];
}
