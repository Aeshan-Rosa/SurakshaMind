import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SurakshaMindApp());
}

const Color kSoftTeal = Color(0xFF4ECDC4);
const Color kCalmGreen = Color(0xFFA8E6CF);
const Color kGentleBlue = Color(0xFF45B8AC);
const Color kLightCream = Color(0xFFF8F9FA);
const Color kDeepTeal = Color(0xFF174E57);
const Color kSoftInk = Color(0xFF30484D);
const Color kWarmCard = Color(0xFFFFF4E8);

enum AppLanguage { english, sinhala }

enum MoodType { joyful, calm, anxious, sad, angry }

class MoodEntry {
  const MoodEntry({required this.date, required this.mood});

  final DateTime date;
  final MoodType mood;
}

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.detectedMood,
  });

  final String text;
  final bool isUser;
  final DateTime timestamp;
  final MoodType? detectedMood;
}

class ExercisePhase {
  const ExercisePhase({
    required this.labelEnglish,
    required this.labelSinhala,
    required this.seconds,
  });

  final String labelEnglish;
  final String labelSinhala;
  final int seconds;
}

class ExerciseModel {
  const ExerciseModel({
    required this.titleEnglish,
    required this.titleSinhala,
    required this.descriptionEnglish,
    required this.descriptionSinhala,
    required this.totalSeconds,
    required this.icon,
    required this.phases,
  });

  final String titleEnglish;
  final String titleSinhala;
  final String descriptionEnglish;
  final String descriptionSinhala;
  final int totalSeconds;
  final IconData icon;
  final List<ExercisePhase> phases;
}

class DoctorProfile {
  const DoctorProfile({
    required this.id,
    required this.nameEnglish,
    required this.nameSinhala,
    required this.specialtyEnglish,
    required this.specialtySinhala,
    required this.approachEnglish,
    required this.approachSinhala,
    required this.availabilityEnglish,
    required this.availabilitySinhala,
    required this.modeEnglish,
    required this.modeSinhala,
    required this.languagesEnglish,
    required this.languagesSinhala,
    required this.isAvailableToday,
  });

  final String id;
  final String nameEnglish;
  final String nameSinhala;
  final String specialtyEnglish;
  final String specialtySinhala;
  final String approachEnglish;
  final String approachSinhala;
  final String availabilityEnglish;
  final String availabilitySinhala;
  final String modeEnglish;
  final String modeSinhala;
  final String languagesEnglish;
  final String languagesSinhala;
  final bool isAvailableToday;
}

class SurakshaMindApp extends StatefulWidget {
  const SurakshaMindApp({super.key});

  @override
  State<SurakshaMindApp> createState() => _SurakshaMindAppState();
}

class _SurakshaMindAppState extends State<SurakshaMindApp> {
  AppLanguage _language = AppLanguage.english;
  bool _languageSelected = false;
  bool _completedOnboarding = false;
  bool _notificationsEnabled = true;
  bool _gentleRemindersEnabled = true;
  bool _privacyModeEnabled = true;
  int _selectedTab = 0;
  int _calmMinutes = 42;
  int _completedSessions = 5;
  String? _selectedDoctorId;
  late List<MoodEntry> _moodEntries = _seedMoodEntries();
  final List<ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    _ensureWelcomeMessage();
  }

  void _ensureWelcomeMessage() {
    if (_messages.isEmpty) {
      _messages.add(
        ChatMessage(
          text: t(
            _language,
            'Hello, I am here with you. You can share how you feel in English or Sinhala, and we can take one gentle step at a time.',
            'හෙලෝ, මම ඔබත් සමඟයි. ඔබට ඉංග්‍රීසි හෝ සිංහලෙන් ඔබේ හැඟීම් බෙදාගන්න පුළුවන්. අපි ටික ටික සන්සුන් පියවරක් ගමු.',
          ),
          isUser: false,
          timestamp: DateTime.now(),
          detectedMood: MoodType.calm,
        ),
      );
    }
  }

  void _completeOnboarding() {
    setState(() {
      _completedOnboarding = true;
    });
  }

  void _chooseInitialLanguage(AppLanguage language) {
    setState(() {
      _languageSelected = true;
      _language = language;
      if (_messages.isNotEmpty && !_messages.first.isUser) {
        _messages[0] = ChatMessage(
          text: t(
            _language,
            'Hello, I am here with you. You can share how you feel in English or Sinhala, and we can take one gentle step at a time.',
            'හෙලෝ, මම ඔබත් සමඟයි. ඔබට ඉංග්‍රීසි හෝ සිංහලෙන් ඔබේ හැඟීම් බෙදාගන්න පුළුවන්. අපි ටිකෙන් ටික සන්සුන් පියවරක් ගමු.',
          ),
          isUser: false,
          timestamp: _messages.first.timestamp,
          detectedMood: MoodType.calm,
        );
      }
    });
  }

  void _setLanguage(AppLanguage language) {
    setState(() {
      _language = language;
      if (_messages.isNotEmpty && !_messages.first.isUser) {
        _messages[0] = ChatMessage(
          text: t(
            _language,
            'Hello, I am here with you. You can share how you feel in English or Sinhala, and we can take one gentle step at a time.',
            'හෙලෝ, මම ඔබත් සමඟයි. ඔබට ඉංග්‍රීසි හෝ සිංහලෙන් ඔබේ හැඟීම් බෙදාගන්න පුළුවන්. අපි ටිකෙන් ටික සන්සුන් පියවරක් ගමු.',
          ),
          isUser: false,
          timestamp: _messages.first.timestamp,
          detectedMood: MoodType.calm,
        );
      }
    });
  }

  void _setSelectedTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  void _logMood(MoodType mood) {
    final now = DateTime.now();
    setState(() {
      _moodEntries = _replaceMoodForDay(
        _moodEntries,
        MoodEntry(date: now, mood: mood),
      );
    });
  }

  void _toggleNotifications(bool value) {
    setState(() {
      _notificationsEnabled = value;
    });
  }

  void _toggleReminders(bool value) {
    setState(() {
      _gentleRemindersEnabled = value;
    });
  }

  void _togglePrivacyMode(bool value) {
    setState(() {
      _privacyModeEnabled = value;
    });
  }

  void _sendMessage(String rawMessage) {
    final message = rawMessage.trim();
    if (message.isEmpty) {
      return;
    }

    final detectedMood = detectMood(message);
    final assistantReply = buildAssistantReply(
      _language,
      message,
      detectedMood,
    );

    setState(() {
      _messages.add(
        ChatMessage(
          text: message,
          isUser: true,
          timestamp: DateTime.now(),
          detectedMood: detectedMood,
        ),
      );
      _messages.add(assistantReply);

      if (!isHighRisk(message)) {
        _moodEntries = _replaceMoodForDay(
          _moodEntries,
          MoodEntry(date: DateTime.now(), mood: detectedMood),
        );
      }
    });
  }

  void _sendVoiceDemoMessage() {
    _sendMessage(
      t(
        _language,
        'I feel overwhelmed today and I need something calming.',
        'අද මට බරක් දැනෙනවා. මට සන්සුන් වෙන්න උදව්වක් ඕන.',
      ),
    );
  }

  void _recordExerciseCompletion(int seconds) {
    setState(() {
      _completedSessions += 1;
      _calmMinutes += math.max(1, (seconds / 60).round());
    });
  }

  void _selectDoctor(String doctorId) {
    setState(() {
      _selectedDoctorId = doctorId;
    });
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsScreen(
          language: _language,
          notificationsEnabled: _notificationsEnabled,
          gentleRemindersEnabled: _gentleRemindersEnabled,
          privacyModeEnabled: _privacyModeEnabled,
          onLanguageChanged: _setLanguage,
          onNotificationsChanged: _toggleNotifications,
          onRemindersChanged: _toggleReminders,
          onPrivacyModeChanged: _togglePrivacyMode,
        ),
      ),
    );
  }

  Future<void> _openProgress() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ProgressScreen(
          language: _language,
          moodEntries: _moodEntries,
          calmMinutes: _calmMinutes,
          completedSessions: _completedSessions,
          chatMessages: _messages.where((message) => message.isUser).length,
        ),
      ),
    );
  }

  Future<void> _openTherapy() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => TherapyScreen(
          language: _language,
          selectedDoctorId: _selectedDoctorId,
          onDoctorSelected: _selectDoctor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: kLightCream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kSoftTeal,
        primary: kSoftTeal,
        secondary: kGentleBlue,
        surface: Colors.white,
      ),
      textTheme: ThemeData.light().textTheme.copyWith(
        headlineLarge: const TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: kDeepTeal,
          letterSpacing: -1.2,
        ),
        headlineMedium: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: kDeepTeal,
          letterSpacing: -0.6,
        ),
        titleLarge: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: kDeepTeal,
        ),
        titleMedium: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: kDeepTeal,
        ),
        bodyLarge: const TextStyle(fontSize: 16, height: 1.45, color: kSoftInk),
        bodyMedium: const TextStyle(
          fontSize: 14,
          height: 1.45,
          color: kSoftInk,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: kDeepTeal,
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: kCalmGreen.withValues(alpha: 0.45),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: kCalmGreen,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide.none,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: kDeepTeal,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        behavior: SnackBarBehavior.floating,
      ),
    );

    return MaterialApp(
      title: 'Suraksha Mind',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: !_languageSelected
          ? LanguageSelectionScreen(onLanguageSelected: _chooseInitialLanguage)
          : !_completedOnboarding
          ? OnboardingScreen(
              language: _language,
              onComplete: _completeOnboarding,
            )
          : MainShell(
              language: _language,
              selectedTab: _selectedTab,
              moodEntries: _moodEntries,
              messages: _messages,
              calmMinutes: _calmMinutes,
              completedSessions: _completedSessions,
              privacyModeEnabled: _privacyModeEnabled,
              onTabSelected: _setSelectedTab,
              onMoodSelected: _logMood,
              onSendMessage: _sendMessage,
              onVoiceDemo: _sendVoiceDemoMessage,
              onExerciseCompleted: _recordExerciseCompletion,
              onOpenSettings: _openSettings,
              onOpenProgress: _openProgress,
              onOpenTherapy: _openTherapy,
            ),
    );
  }
}

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({required this.onLanguageSelected, super.key});

  final ValueChanged<AppLanguage> onLanguageSelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF5FFFD), Color(0xFFEAF9F7), kLightCream],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Suraksha Mind',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const Spacer(),
                Text(
                  'Choose your language\nඔබේ භාෂාව තෝරන්න',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  'Pick English or Sinhala to continue.\nඉදිරියට යාමට ඉංග්‍රීසි හෝ සිංහල තෝරන්න.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(36),
                    boxShadow: [
                      BoxShadow(
                        color: kSoftTeal.withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _LanguageOptionButton(
                        key: const Key('language-english'),
                        title: 'English',
                        subtitle: 'Continue in English',
                        icon: Icons.language_rounded,
                        onTap: () => onLanguageSelected(AppLanguage.english),
                      ),
                      const SizedBox(height: 14),
                      _LanguageOptionButton(
                        key: const Key('language-sinhala'),
                        title: 'සිංහල',
                        subtitle: 'සිංහලෙන් ඉදිරියට යන්න',
                        icon: Icons.translate_rounded,
                        onTap: () => onLanguageSelected(AppLanguage.sinhala),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionButton extends StatelessWidget {
  const _LanguageOptionButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: kDeepTeal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    required this.language,
    required this.onComplete,
    super.key,
  });

  final AppLanguage language;
  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_pageIndex == 2) {
      widget.onComplete();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = widget.language;
    final pages = [
      _OnboardingContent(
        badge: t(language, 'Welcome', 'සාදරයෙන් පිළිගනිමු'),
        title: t(
          language,
          'A calm space for difficult days',
          'අමාරු දවස් සඳහා සන්සුන් අවකාශයක්',
        ),
        description: t(
          language,
          'Suraksha Mind offers gentle mental health support for students and young people who need immediate, stigma-free care.',
          'Suraksha Mind කියන්නේ වහාම, ලැජ්ජාවක් නැතිව, සන්සුන් මානසික සහාය අවශ්‍ය සිසුන්ට සහ යෞවනයන්ට උදව් කරන ආරක්ෂිත ඉඩක්.',
        ),
        visual: const _IllustrationCard(
          gradient: [kSoftTeal, kGentleBlue],
          icon: Icons.favorite_rounded,
        ),
      ),
      _OnboardingContent(
        badge: t(language, 'Privacy first', 'රහස්‍යතාව පළමුව'),
        title: t(
          language,
          'Anonymous by design',
          'නිර්මාණයෙන්ම අනන්‍යතාව රහිතයි',
        ),
        description: t(
          language,
          'No account is needed for the basic experience. Your mood check-ins stay on the device in this starter build.',
          'මූලික අත්දැකීම සඳහා ගිණුමක් අවශ්‍ය නැහැ. මෙම මූලික අනුවාදයේ ඔබගේ මනෝභාව සටහන් උපාංගය තුළම තබාගනී.',
        ),
        visual: const _IllustrationCard(
          gradient: [kCalmGreen, kSoftTeal],
          icon: Icons.shield_moon_rounded,
        ),
      ),
      _OnboardingContent(
        badge: t(language, 'Extra care', 'අමතර සහාය'),
        title: t(
          language,
          'Online sessions and trusted doctors',
          'මාර්ගගත සැසි සහ විශ්වාසවන්ත වෛද්‍යවරු',
        ),
        description: t(
          language,
          'Choose an available counselor or doctor for a remote session whenever you need more personal support.',
          'ඔබට වැඩි පෞද්ගලික සහාය අවශ්‍ය වෙලාවක මාර්ගගත සැසියක් සඳහා ලබාගත හැකි උපදේශකයෙකු හෝ වෛද්‍යවරයෙකු තෝරන්න.',
        ),
        visual: const _IllustrationCard(
          gradient: [Color(0xFF8EC5FC), Color(0xFFE0C3FC)],
          icon: Icons.video_camera_front_rounded,
        ),
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5FFFD), Color(0xFFE8F8F3), kLightCream],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Suraksha Mind',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.onComplete,
                      child: Text(t(language, 'Skip', 'ඉක්මවන්න')),
                    ),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _pageIndex = index;
                      });
                    },
                    itemCount: pages.length,
                    itemBuilder: (context, index) {
                      final page = pages[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.82),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(page.badge),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              page.title,
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              page.description,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 28),
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(36),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Colors.white, Color(0xFFF0FBF8)],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: kSoftTeal.withValues(alpha: 0.12),
                                      blurRadius: 24,
                                      offset: const Offset(0, 18),
                                    ),
                                  ],
                                ),
                                child: page.visual,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: List.generate(
                    pages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.only(right: 8),
                      width: _pageIndex == index ? 26 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _pageIndex == index
                            ? kDeepTeal
                            : kSoftTeal.withValues(alpha: 0.26),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (_pageIndex > 0)
                      OutlinedButton(
                        onPressed: () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        },
                        child: Text(t(language, 'Back', 'ආපසු')),
                      )
                    else
                      const SizedBox.shrink(),
                    const Spacer(),
                    FilledButton.icon(
                      key: _pageIndex == 2
                          ? const Key('onboarding-start')
                          : const Key('onboarding-next'),
                      onPressed: _goNext,
                      icon: Icon(
                        _pageIndex == 2
                            ? Icons.favorite
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _pageIndex == 2
                            ? t(language, 'Start support', 'සහාය ආරම්භ කරන්න')
                            : t(language, 'Next', 'ඊළඟ'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingContent {
  const _OnboardingContent({
    required this.badge,
    required this.title,
    required this.description,
    required this.visual,
  });

  final String badge;
  final String title;
  final String description;
  final Widget visual;
}

class _IllustrationCard extends StatelessWidget {
  const _IllustrationCard({required this.gradient, required this.icon});

  final List<Color> gradient;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(colors: gradient),
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
            Icon(icon, size: 76, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class MainShell extends StatelessWidget {
  const MainShell({
    required this.language,
    required this.selectedTab,
    required this.moodEntries,
    required this.messages,
    required this.calmMinutes,
    required this.completedSessions,
    required this.privacyModeEnabled,
    required this.onTabSelected,
    required this.onMoodSelected,
    required this.onSendMessage,
    required this.onVoiceDemo,
    required this.onExerciseCompleted,
    required this.onOpenSettings,
    required this.onOpenProgress,
    required this.onOpenTherapy,
    super.key,
  });

  final AppLanguage language;
  final int selectedTab;
  final List<MoodEntry> moodEntries;
  final List<ChatMessage> messages;
  final int calmMinutes;
  final int completedSessions;
  final bool privacyModeEnabled;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<MoodType> onMoodSelected;
  final ValueChanged<String> onSendMessage;
  final VoidCallback onVoiceDemo;
  final ValueChanged<int> onExerciseCompleted;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenProgress;
  final VoidCallback onOpenTherapy;

  @override
  Widget build(BuildContext context) {
    final titles = [
      t(language, 'Home', 'මුල් පිටුව'),
      t(language, 'Chat', 'කතාබහ'),
      t(language, 'Mood', 'මනෝභාවය'),
      t(language, 'Calm', 'සන්සුන් වීම'),
      t(language, 'Support', 'සහාය'),
    ];

    final screens = [
      HomeScreen(
        language: language,
        moodEntries: moodEntries,
        calmMinutes: calmMinutes,
        completedSessions: completedSessions,
        privacyModeEnabled: privacyModeEnabled,
        onMoodSelected: onMoodSelected,
        onOpenTab: onTabSelected,
        onOpenProgress: onOpenProgress,
        onOpenSettings: onOpenSettings,
        onOpenTherapy: onOpenTherapy,
      ),
      ChatScreen(
        language: language,
        messages: messages,
        onSendMessage: onSendMessage,
        onVoiceDemo: onVoiceDemo,
      ),
      MoodTrackerScreen(language: language, moodEntries: moodEntries),
      ExercisesScreen(language: language, onCompleted: onExerciseCompleted),
      SupportScreen(
        language: language,
        onOpenChat: () => onTabSelected(1),
        onOpenTherapy: onOpenTherapy,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[selectedTab]),
        actions: [
          IconButton(
            tooltip: t(language, 'Progress', 'ප්‍රගතිය'),
            onPressed: onOpenProgress,
            icon: const Icon(Icons.insights_rounded),
          ),
          IconButton(
            tooltip: t(language, 'Settings', 'සැකසුම්'),
            onPressed: onOpenSettings,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF9FFFD), kLightCream],
          ),
        ),
        child: IndexedStack(index: selectedTab, children: screens),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: onTabSelected,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: titles[0],
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: const Icon(Icons.chat_rounded),
            label: titles[1],
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month_rounded),
            label: titles[2],
          ),
          NavigationDestination(
            icon: const Icon(Icons.air_rounded),
            selectedIcon: const Icon(Icons.self_improvement_rounded),
            label: titles[3],
          ),
          NavigationDestination(
            icon: const Icon(Icons.phone_in_talk_outlined),
            selectedIcon: const Icon(Icons.support_agent_rounded),
            label: titles[4],
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.language,
    required this.moodEntries,
    required this.calmMinutes,
    required this.completedSessions,
    required this.privacyModeEnabled,
    required this.onMoodSelected,
    required this.onOpenTab,
    required this.onOpenProgress,
    required this.onOpenSettings,
    required this.onOpenTherapy,
    super.key,
  });

  final AppLanguage language;
  final List<MoodEntry> moodEntries;
  final int calmMinutes;
  final int completedSessions;
  final bool privacyModeEnabled;
  final ValueChanged<MoodType> onMoodSelected;
  final ValueChanged<int> onOpenTab;
  final VoidCallback onOpenProgress;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenTherapy;

  @override
  Widget build(BuildContext context) {
    final todayMood = moodForDate(moodEntries, DateTime.now());
    final streak = calculateStreak(moodEntries);
    final quote = quoteOfTheDay(language);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kDeepTeal, kGentleBlue, kSoftTeal],
              ),
              boxShadow: [
                BoxShadow(
                  color: kGentleBlue.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        t(
                          language,
                          'Private and local',
                          'පෞද්ගලික සහ උපාංගයේ පමණි',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      privacyModeEnabled
                          ? Icons.shield_rounded
                          : Icons.shield_outlined,
                      color: Colors.white,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  t(
                    language,
                    'How are you feeling today?',
                    'අද ඔබට කොහොමද දැනෙන්නේ?',
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  t(
                    language,
                    'Check in privately, talk to the AI companion, or start a calming exercise.',
                    'පෞද්ගලිකව මනෝභාවය සටහන් කරන්න, AI මිතුරා සමඟ කතා කරන්න, නැත්නම් සන්සුන් වීමේ ව්‍යායාමයක් ආරම්භ කරන්න.',
                  ),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: MoodType.values
                      .map(
                        (mood) => MoodButton(
                          language: language,
                          mood: mood,
                          isSelected: todayMood?.mood == mood,
                          onTap: () => onMoodSelected(mood),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  title: t(language, 'Streak', 'අඛණ්ඩ දින'),
                  value: '$streak',
                  subtitle: t(language, 'days of check-ins', 'සටහන් කළ දින'),
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFE67E22),
                  background: kWarmCard,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetricCard(
                  title: t(language, 'Calm time', 'සන්සුන් කාලය'),
                  value: '$calmMinutes',
                  subtitle: t(
                    language,
                    'minutes practiced',
                    'මිනිත්තු පුහුණු කළා',
                  ),
                  icon: Icons.spa_rounded,
                  iconColor: kGentleBlue,
                  background: const Color(0xFFEAF9F7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            t(language, 'Quick actions', 'ඉක්මන් ක්‍රියා'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              HomeActionCard(
                key: const Key('quick-chat'),
                title: t(language, 'Open chat', 'කතාබහ අරින්න'),
                subtitle: t(
                  language,
                  'Get immediate support',
                  'ක්ෂණික සහාය ගන්න',
                ),
                icon: Icons.chat_rounded,
                accent: kSoftTeal,
                onTap: () => onOpenTab(1),
              ),
              HomeActionCard(
                title: t(language, 'Mood tracker', 'මනෝභාව සටහන'),
                subtitle: t(language, 'See your patterns', 'ඔබගේ රටා බලන්න'),
                icon: Icons.calendar_month_rounded,
                accent: kCalmGreen,
                onTap: () => onOpenTab(2),
              ),
              HomeActionCard(
                key: const Key('quick-therapy'),
                title: t(language, 'Online therapy', 'මාර්ගගත ප්‍රතිකාර'),
                subtitle: t(
                  language,
                  'Choose an available doctor',
                  'ලබාගත හැකි වෛද්‍යවරයෙකු තෝරන්න',
                ),
                icon: Icons.video_camera_front_rounded,
                accent: const Color(0xFF8EC5FC),
                onTap: onOpenTherapy,
              ),
              HomeActionCard(
                title: t(language, 'Breathing', 'හුස්ම ව්‍යායාම'),
                subtitle: t(
                  language,
                  'Ground yourself gently',
                  'ශරීරය සන්සුන් කරගන්න',
                ),
                icon: Icons.self_improvement_rounded,
                accent: kGentleBlue,
                onTap: () => onOpenTab(3),
              ),
              HomeActionCard(
                title: t(language, 'Helplines', 'හෙල්ප්ලයින්'),
                subtitle: t(
                  language,
                  'Reach urgent support',
                  'ඉක්මන් සහාය සොයන්න',
                ),
                icon: Icons.support_agent_rounded,
                accent: const Color(0xFFF2A65A),
                onTap: () => onOpenTab(4),
              ),
              HomeActionCard(
                title: t(language, 'Progress', 'ප්‍රගතිය'),
                subtitle: t(
                  language,
                  '$completedSessions calm sessions',
                  'සම්පූර්ණ කළ සැසි $completedSessions',
                ),
                icon: Icons.insights_rounded,
                accent: const Color(0xFF82C91E),
                onTap: onOpenProgress,
              ),
              HomeActionCard(
                title: t(language, 'Settings', 'සැකසුම්'),
                subtitle: t(
                  language,
                  'Language and privacy',
                  'භාෂාව සහ රහස්‍යතාව',
                ),
                icon: Icons.tune_rounded,
                accent: const Color(0xFF8EC5FC),
                onTap: onOpenSettings,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(language, 'Daily encouragement', 'දෛනික උද්යෝගය'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  '"$quote"',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Icon(
                      Icons.favorite_rounded,
                      color: kSoftTeal.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t(
                          language,
                          'You do not need to solve everything today. One safe step is enough.',
                          'අදම සෑම දෙයක්ම විසඳන්න ඕන නැහැ. ආරක්ෂිත පියවරක් එකක් පමණක් ප්‍රමාණවත්.',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MoodButton extends StatelessWidget {
  const MoodButton({
    required this.language,
    required this.mood,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final AppLanguage language;
  final MoodType mood;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final baseColor = moodColor(mood);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.2),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(moodEmoji(mood), style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              moodLabel(language, mood),
              style: TextStyle(
                color: Colors.white.withValues(alpha: isSelected ? 1 : 0.92),
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle, color: baseColor, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.background,
    super.key,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          Text(subtitle),
        ],
      ),
    );
  }
}

class HomeActionCard extends StatelessWidget {
  const HomeActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.of(context).size.width - 54) / 2;
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.16),
                blurRadius: 20,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(height: 18),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(subtitle),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    required this.language,
    required this.messages,
    required this.onSendMessage,
    required this.onVoiceDemo,
    super.key,
  });

  final AppLanguage language;
  final List<ChatMessage> messages;
  final ValueChanged<String> onSendMessage;
  final VoidCallback onVoiceDemo;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.messages.length != widget.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent + 100,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text;
    _controller.clear();
    widget.onSendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = [
      t(widget.language, 'I feel anxious', 'මට කනස්සල්ලක් දැනෙනවා'),
      t(widget.language, 'I need help sleeping', 'මට නිදාගන්න උදව් ඕන'),
      t(
        widget.language,
        'Teach me to breathe slowly',
        'මට හෙමින් හුස්ම ගන්න උගන්වන්න',
      ),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF9F7),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.favorite_rounded, color: kSoftTeal),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    t(
                      widget.language,
                      'Share what is on your mind. The companion responds with supportive, local-first guidance.',
                      'ඔබේ සිතේ තිබෙන දේ කියන්න. AI මිතුරා උණුසුම් සහායක මාර්ගෝපදේශනයක් සමඟ ප්‍රතිචාර දෙනවා.',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
            itemCount: widget.messages.length,
            itemBuilder: (context, index) {
              final message = widget.messages[index];
              return Align(
                alignment: message.isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 340),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: message.isUser ? kDeepTeal : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(22),
                      topRight: const Radius.circular(22),
                      bottomLeft: Radius.circular(message.isUser ? 22 : 8),
                      bottomRight: Radius.circular(message.isUser ? 8 : 22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.text,
                        style: TextStyle(
                          color: message.isUser ? Colors.white : kSoftInk,
                          height: 1.45,
                        ),
                      ),
                      if (message.detectedMood != null && !message.isUser) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: moodColor(
                              message.detectedMood!,
                            ).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${moodEmoji(message.detectedMood!)} ${moodLabel(widget.language, message.detectedMood!)}',
                            style: TextStyle(
                              color: moodColor(message.detectedMood!),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: suggestions
                      .map(
                        (suggestion) => ActionChip(
                          label: Text(suggestion),
                          onPressed: () => widget.onSendMessage(suggestion),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('chat-input'),
                        controller: _controller,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: t(
                            widget.language,
                            'Type how you feel...',
                            'ඔබට කොහොමද දැනෙන්නේ කියලා ලියන්න...',
                          ),
                          filled: true,
                          fillColor: kLightCream,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      tooltip: t(widget.language, 'Voice demo', 'හඬ ආදර්ශය'),
                      onPressed: widget.onVoiceDemo,
                      icon: const Icon(Icons.mic_rounded),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      key: const Key('chat-send'),
                      tooltip: t(widget.language, 'Send', 'යවන්න'),
                      onPressed: _submit,
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class MoodTrackerScreen extends StatelessWidget {
  const MoodTrackerScreen({
    required this.language,
    required this.moodEntries,
    super.key,
  });

  final AppLanguage language;
  final List<MoodEntry> moodEntries;

  @override
  Widget build(BuildContext context) {
    final recentDays = List.generate(
      28,
      (index) => DateTime.now().subtract(Duration(days: 27 - index)),
    );
    final total = moodEntries.length;
    final calmCount = moodEntries
        .where(
          (entry) =>
              entry.mood == MoodType.calm || entry.mood == MoodType.joyful,
        )
        .length;
    final commonMood = mostCommonMood(moodEntries) ?? MoodType.calm;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  title: t(language, 'Entries', 'සටහන්'),
                  value: '$total',
                  subtitle: t(language, 'mood check-ins', 'මනෝභාව සටහන්'),
                  icon: Icons.edit_note_rounded,
                  iconColor: kSoftTeal,
                  background: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetricCard(
                  title: t(language, 'Balanced days', 'සන්සුන් දින'),
                  value: total == 0
                      ? '0%'
                      : '${((calmCount / total) * 100).round()}%',
                  subtitle: t(
                    language,
                    'calm or hopeful',
                    'සන්සුන් හෝ සුබවාදී',
                  ),
                  icon: Icons.favorite_border_rounded,
                  iconColor: const Color(0xFF2ECC71),
                  background: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(language, 'Mood calendar', 'මනෝභාව දින දර්ශනය'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  t(
                    language,
                    'A simple 4-week view of your recent check-ins.',
                    'ඔබගේ අලුත්ම සති 4 මනෝභාව සටහන් සරලව බලන්න.',
                  ),
                ),
                const SizedBox(height: 18),
                GridView.builder(
                  itemCount: recentDays.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final day = recentDays[index];
                    final entry = moodForDate(moodEntries, day);
                    return Container(
                      decoration: BoxDecoration(
                        color: entry == null
                            ? kLightCream
                            : moodColor(entry.mood).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: entry == null
                              ? Colors.transparent
                              : moodColor(entry.mood).withValues(alpha: 0.32),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${day.day}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(entry == null ? '•' : moodEmoji(entry.mood)),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(language, 'Recent history', 'අලුත්ම ඉතිහාසය'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...moodEntries
                    .take(7)
                    .map(
                      (entry) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: moodColor(
                            entry.mood,
                          ).withValues(alpha: 0.16),
                          child: Text(moodEmoji(entry.mood)),
                        ),
                        title: Text(moodLabel(language, entry.mood)),
                        subtitle: Text(formatDate(entry.date)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                const SizedBox(height: 4),
                Text(
                  '${t(language, 'Most common mood', 'වැඩිපුරම පෙනුණු හැඟීම')}: ${moodEmoji(commonMood)} ${moodLabel(language, commonMood)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({
    required this.language,
    required this.onCompleted,
    super.key,
  });

  final AppLanguage language;
  final ValueChanged<int> onCompleted;

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  Timer? _timer;
  int _selectedExerciseIndex = 0;
  int _remainingSeconds = kExercises.first.totalSeconds;
  bool _running = false;

  ExerciseModel get _exercise => kExercises[_selectedExerciseIndex];

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _resetForExercise(int index) {
    _timer?.cancel();
    _pulseController.stop();
    setState(() {
      _selectedExerciseIndex = index;
      _remainingSeconds = kExercises[index].totalSeconds;
      _running = false;
    });
  }

  void _toggleSession() {
    if (_running) {
      _timer?.cancel();
      _pulseController.stop();
      setState(() {
        _running = false;
      });
      return;
    }

    if (_remainingSeconds == 0) {
      _remainingSeconds = _exercise.totalSeconds;
    }

    _pulseController.repeat(reverse: true);
    setState(() {
      _running = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 1) {
        timer.cancel();
        _pulseController.stop();
        widget.onCompleted(_exercise.totalSeconds);
        setState(() {
          _remainingSeconds = 0;
          _running = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                widget.language,
                '${exerciseTitle(widget.language, _exercise)} complete. Nice work staying with your breath.',
                '${exerciseTitle(widget.language, _exercise)} අවසන්. ඔබ හුස්ම සමඟ රැඳී සිටි එක ලස්සනයි.',
              ),
            ),
          ),
        );
        return;
      }

      setState(() {
        _remainingSeconds -= 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = 1 - (_remainingSeconds / _exercise.totalSeconds);
    final phaseLabel = currentPhaseLabel(
      widget.language,
      _exercise,
      _remainingSeconds,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFEAFBF6), Colors.white],
              ),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = _running
                        ? 0.92 + (_pulseController.value * 0.16)
                        : 1.0;
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 220,
                          height: 220,
                          child: CircularProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            strokeWidth: 12,
                            backgroundColor: kSoftTeal.withValues(alpha: 0.14),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              kGentleBlue,
                            ),
                          ),
                        ),
                        Container(
                          width: 170,
                          height: 170,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [kSoftTeal, kGentleBlue],
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _exercise.icon,
                                color: Colors.white,
                                size: 34,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                formatTimer(_remainingSeconds),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                              Text(
                                phaseLabel,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.92,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  exerciseTitle(widget.language, _exercise),
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  exerciseDescription(widget.language, _exercise),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: _toggleSession,
                      icon: Icon(
                        _running
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        _running
                            ? t(widget.language, 'Pause', 'නවත්වන්න')
                            : t(widget.language, 'Start', 'ආරම්භ කරන්න'),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          _resetForExercise(_selectedExerciseIndex),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(t(widget.language, 'Reset', 'නැවත සකසන්න')),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            t(widget.language, 'Exercises', 'ව්‍යායාම'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          ...List.generate(kExercises.length, (index) {
            final item = kExercises[index];
            final selected = index == _selectedExerciseIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => _resetForExercise(index),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFEAF9F7) : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: selected ? kSoftTeal : Colors.transparent,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: kSoftTeal.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(item.icon, color: kDeepTeal),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exerciseTitle(widget.language, item),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(exerciseDescription(widget.language, item)),
                          ],
                        ),
                      ),
                      Text('${item.totalSeconds}s'),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({
    required this.language,
    required this.onOpenChat,
    required this.onOpenTherapy,
    super.key,
  });

  final AppLanguage language;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenTherapy;

  Future<void> _copyNumber(BuildContext context, String number) async {
    await Clipboard.setData(ClipboardData(text: number));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          t(
            language,
            '$number copied to clipboard.',
            '$number clipboard එකට copy කළා.',
          ),
        ),
      ),
    );
  }

  Future<void> _showHelpline(
    BuildContext context,
    String number,
    String title,
    String description,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(
          '$description\n\n${t(language, 'Helpline number', 'හෙල්ප්ලයින් අංකය')}: $number',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t(language, 'Close', 'වසන්න')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _copyNumber(context, number);
            },
            child: Text(t(language, 'Copy number', 'අංකය copy කරන්න')),
          ),
        ],
      ),
    );
  }

  Future<void> _showSafetyPlan(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          t(language, 'Immediate safety plan', 'ක්ෂණික ආරක්ෂිත සැලැස්ම'),
        ),
        content: Text(
          t(
            language,
            '1. Move closer to a trusted adult or friend.\n2. Call 1926 or 1333 now.\n3. Put distance between yourself and anything sharp or dangerous.\n4. Keep breathing with slow counts of 4 in and 4 out.',
            '1. විශ්වාසවන්ත වැඩිහිටියෙක් හෝ මිතුරෙකු අසළට යන්න.\n2. දැන්ම 1926 හෝ 1333 අමතන්න.\n3. තුවාල විය හැකි දේවල් වලින් ඈත් වෙන්න.\n4. 4 ගණන් ඇතුළට, 4 ගණන් පිටට හුස්ම ගන්න.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t(language, 'Close', 'වසන්න')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFF3E5), Color(0xFFFFF9F2)],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    t(language, 'Emergency support', 'හදිසි සහාය'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  t(
                    language,
                    'You do not have to handle this alone.',
                    'මෙය ඔබට තනිවම පාලනය කරන්න ඕන නැහැ.',
                  ),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  t(
                    language,
                    'Use one tap to open helpline details, copy the number, or move to the chat companion.',
                    'එක් තට්ටුවකින් හෙල්ප්ලයින් විස්තර බලන්න, අංකය පිටපත් කරන්න, නැත්නම් කතාබස් මිතුරා වෙත යන්න.',
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => _showSafetyPlan(context),
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: Text(t(language, "I'm not okay", 'මම හොඳ නැහැ')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SupportTile(
            title: '1926',
            subtitle: t(
              language,
              'National mental health support line',
              'ජාතික මානසික සෞඛ්‍ය සහාය අංකය',
            ),
            icon: Icons.phone_in_talk_rounded,
            onTap: () => _showHelpline(
              context,
              '1926',
              '1926',
              t(
                language,
                'This line is intended for mental health support and urgent guidance.',
                'මෙම අංකය මානසික සෞඛ්‍ය සහාය සහ ඉක්මන් මාර්ගෝපදේශනය සඳහායි.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          SupportTile(
            title: '1333',
            subtitle: t(
              language,
              'Additional emergency support channel',
              'අමතර හදිසි සහාය මාර්ගය',
            ),
            icon: Icons.health_and_safety_rounded,
            onTap: () => _showHelpline(
              context,
              '1333',
              '1333',
              t(
                language,
                'Keep this number ready if you need rapid support or someone to contact for help.',
                'ඉක්මන් සහාය අවශ්‍ය නම් හෝ උදව් සඳහා කෙනෙකු සම්බන්ධ කරගන්න ඕන නම් මේ අංකය තබාගන්න.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          SupportTile(
            title: t(
              language,
              'Talk to AI companion',
              'AI මිතුරා සමඟ කතා කරන්න',
            ),
            subtitle: t(
              language,
              'Move to the private chat screen',
              'පෞද්ගලික කතාබස් තිරයට යන්න',
            ),
            icon: Icons.chat_rounded,
            onTap: onOpenChat,
          ),
          const SizedBox(height: 12),
          SupportTile(
            title: t(
              language,
              'Online therapy sessions',
              'මාර්ගගත ප්‍රතිකාර සැසි',
            ),
            subtitle: t(
              language,
              'Choose available doctors and counselors',
              'ලබාගත හැකි වෛද්‍යවරුන් සහ උපදේශකයන් තෝරන්න',
            ),
            icon: Icons.video_call_rounded,
            onTap: onOpenTherapy,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(
                    language,
                    'Grounding checklist',
                    'සන්සුන් කරගැනීමේ ලැයිස්තුව',
                  ),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                ...[
                  t(language, 'Drink a little water.', 'වතුර ටිකක් බොන්න.'),
                  t(
                    language,
                    'Name 5 things you can see.',
                    'ඔබට පේන දේවල් 5ක් කියන්න.',
                  ),
                  t(
                    language,
                    'Sit near someone you trust.',
                    'ඔබ විශ්වාස කරන කෙනෙකු අසළ ඉඳගන්න.',
                  ),
                  t(
                    language,
                    'Keep your phone charged and nearby.',
                    'ඔබේ දුරකථනය charge කර අසළ තබාගන්න.',
                  ),
                ].map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: kSoftTeal,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(item)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SupportTile extends StatelessWidget {
  const SupportTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: kWarmCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: const Color(0xFFCC7A00)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(subtitle),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class TherapyScreen extends StatelessWidget {
  const TherapyScreen({
    required this.language,
    required this.selectedDoctorId,
    required this.onDoctorSelected,
    super.key,
  });

  final AppLanguage language;
  final String? selectedDoctorId;
  final ValueChanged<String> onDoctorSelected;

  @override
  Widget build(BuildContext context) {
    final selectedDoctor = doctorById(selectedDoctorId);
    final availableDoctors = kDoctors
        .where((doctor) => doctor.isAvailableToday)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(t(language, 'Online therapy', 'මාර්ගගත ප්‍රතිකාර')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE9F6FF), Colors.white],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    t(language, 'Remote support', 'දුරස්ථ සහාය'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  t(
                    language,
                    'Choose a doctor or counselor for an online session',
                    'මාර්ගගත සැසියක් සඳහා වෛද්‍යවරයෙකු හෝ උපදේශකයෙකු තෝරන්න',
                  ),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  t(
                    language,
                    'This demo screen helps users explore available professionals, session modes, and time slots before real booking is connected.',
                    'මෙම demo තිරය සත්‍ය වෙන්කිරීම සම්බන්ධ කිරීමට පෙර ලබාගත හැකි වෘත්තිකයන්, සැසි ආකාර, සහ වේලාවන් බැලීමට උපකාර කරයි.',
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    TherapyFactChip(
                      label: t(language, 'Video sessions', 'වීඩියෝ සැසි'),
                    ),
                    TherapyFactChip(
                      label: t(language, 'Chat follow-up', 'කතාබස් පසුසහාය'),
                    ),
                    TherapyFactChip(
                      label: t(
                        language,
                        'Sinhala and English',
                        'සිංහල සහ ඉංග්‍රීසි',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (selectedDoctor != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF9F7),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t(language, 'Selected doctor', 'තෝරාගත් වෛද්‍යවරයා'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    doctorName(language, selectedDoctor),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(doctorSpecialty(language, selectedDoctor)),
                  const SizedBox(height: 12),
                  Text(
                    '${t(language, 'Available slot', 'ලබාගත හැකි වේලාව')}: ${doctorAvailability(language, selectedDoctor)}',
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            t(language, 'Available professionals', 'ලබාගත හැකි වෘත්තිකයන්'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          ...availableDoctors.map(
            (doctor) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: DoctorCard(
                language: language,
                doctor: doctor,
                isSelected: selectedDoctorId == doctor.id,
                onSelected: () {
                  onDoctorSelected(doctor.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t(
                          language,
                          'Selected ${doctor.nameEnglish} for the next online session.',
                          '${doctor.nameSinhala} මීළඟ මාර්ගගත සැසිය සඳහා තෝරාගත්තා.',
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(language, 'Before your session', 'සැසියට පෙර'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                ...[
                  t(
                    language,
                    'Find a quiet place with a charged phone.',
                    'නිශ්ශබ්ද ස්ථානයක් සහ charge කළ දුරකථනයක් සූදානම් කරගන්න.',
                  ),
                  t(
                    language,
                    'Keep water nearby and use headphones if possible.',
                    'වතුර අසළ තබාගන්න සහ හැකි නම් හෙඩ්ෆෝන් භාවිතා කරන්න.',
                  ),
                  t(
                    language,
                    'Write one or two things you want help with.',
                    'ඔබට උදව් අවශ්‍ය කරුණු එකක් හෝ දෙකක් ලියා තබන්න.',
                  ),
                ].map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: kSoftTeal,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(item)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TherapyFactChip extends StatelessWidget {
  const TherapyFactChip({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class DoctorCard extends StatelessWidget {
  const DoctorCard({
    required this.language,
    required this.doctor,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  final AppLanguage language;
  final DoctorProfile doctor;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isSelected ? kSoftTeal : Colors.transparent,
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: kGentleBlue.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.person_rounded, color: kDeepTeal),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctorName(language, doctor),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(doctorSpecialty(language, doctor)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF9F7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  t(language, 'Available', 'ලබාගත හැක'),
                  style: const TextStyle(
                    color: kDeepTeal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(doctorApproach(language, doctor)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TherapyFactChip(
                label:
                    '${t(language, 'Mode', 'ක්‍රමය')}: ${doctorMode(language, doctor)}',
              ),
              TherapyFactChip(
                label:
                    '${t(language, 'Languages', 'භාෂා')}: ${doctorLanguages(language, doctor)}',
              ),
              TherapyFactChip(
                label:
                    '${t(language, 'Time', 'වේලාව')}: ${doctorAvailability(language, doctor)}',
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: Key('choose-doctor-${doctor.id}'),
              onPressed: onSelected,
              icon: Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.video_call_rounded,
              ),
              label: Text(
                isSelected
                    ? t(language, 'Selected', 'තෝරාගෙන ඇත')
                    : t(language, 'Choose doctor', 'වෛද්‍යවරයා තෝරන්න'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.language,
    required this.notificationsEnabled,
    required this.gentleRemindersEnabled,
    required this.privacyModeEnabled,
    required this.onLanguageChanged,
    required this.onNotificationsChanged,
    required this.onRemindersChanged,
    required this.onPrivacyModeChanged,
    super.key,
  });

  final AppLanguage language;
  final bool notificationsEnabled;
  final bool gentleRemindersEnabled;
  final bool privacyModeEnabled;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onRemindersChanged;
  final ValueChanged<bool> onPrivacyModeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppLanguage _language = widget.language;
  late bool _notificationsEnabled = widget.notificationsEnabled;
  late bool _gentleRemindersEnabled = widget.gentleRemindersEnabled;
  late bool _privacyModeEnabled = widget.privacyModeEnabled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t(_language, 'Settings', 'සැකසුම්'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(_language, 'Language', 'භාෂාව'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                SegmentedButton<AppLanguage>(
                  segments: [
                    ButtonSegment<AppLanguage>(
                      value: AppLanguage.english,
                      label: const Text('English'),
                    ),
                    ButtonSegment<AppLanguage>(
                      value: AppLanguage.sinhala,
                      label: const Text('සිංහල'),
                    ),
                  ],
                  selected: {_language},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _language = selection.first;
                    });
                    widget.onLanguageChanged(selection.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: _notificationsEnabled,
                  title: Text(t(_language, 'Notifications', 'දැනුම්දීම්')),
                  subtitle: Text(
                    t(
                      _language,
                      'Allow calming prompts and updates',
                      'සන්සුන් කිරීමේ මතක් කිරීම් සහ යාවත්කාලීන ලබාගන්න',
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _notificationsEnabled = value;
                    });
                    widget.onNotificationsChanged(value);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _gentleRemindersEnabled,
                  title: Text(
                    t(_language, 'Gentle reminders', 'මෘදු මතක් කිරීම්'),
                  ),
                  subtitle: Text(
                    t(
                      _language,
                      'Encouragement for check-ins and breathing',
                      'මනෝභාව සටහන් සහ හුස්ම ව්‍යායාම සඳහා උද්යෝගය',
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _gentleRemindersEnabled = value;
                    });
                    widget.onRemindersChanged(value);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _privacyModeEnabled,
                  title: Text(
                    t(_language, 'Privacy mode', 'රහස්‍යතා ප්‍රකාරය'),
                  ),
                  subtitle: Text(
                    t(
                      _language,
                      'Keep the experience local and anonymous',
                      'අත්දැකීම උපාංගය තුළම සහ අනන්‍යතාව රහිතව තබාගන්න',
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _privacyModeEnabled = value;
                    });
                    widget.onPrivacyModeChanged(value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF9F7),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(_language, 'About Suraksha Mind', 'Suraksha Mind ගැන'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  t(
                    _language,
                    'This Flutter starter app keeps data in memory and demonstrates a private mental health support flow with bilingual UI.',
                    'මෙය මතකයේ දත්ත තබාගෙන ද්විභාෂා අතුරුමුහුණතක් සමඟ පෞද්ගලික මානසික සෞඛ්‍ය සහාය ප්‍රවාහයක් පෙන්වන Flutter ආදර්ශ යෙදුමකි.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    required this.language,
    required this.moodEntries,
    required this.calmMinutes,
    required this.completedSessions,
    required this.chatMessages,
    super.key,
  });

  final AppLanguage language;
  final List<MoodEntry> moodEntries;
  final int calmMinutes;
  final int completedSessions;
  final int chatMessages;

  @override
  Widget build(BuildContext context) {
    final streak = calculateStreak(moodEntries);
    final mostFrequent = mostCommonMood(moodEntries) ?? MoodType.calm;

    return Scaffold(
      appBar: AppBar(title: Text(t(language, 'Progress', 'ප්‍රගතිය'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  title: t(language, 'Current streak', 'දැනට අඛණ්ඩතාව'),
                  value: '$streak',
                  subtitle: t(language, 'days', 'දින'),
                  icon: Icons.bolt_rounded,
                  iconColor: const Color(0xFFE67E22),
                  background: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetricCard(
                  title: t(language, 'Chat check-ins', 'කතාබස් සටහන්'),
                  value: '$chatMessages',
                  subtitle: t(language, 'messages shared', 'බෙදාගත් පණිවිඩ'),
                  icon: Icons.chat_bubble_rounded,
                  iconColor: kGentleBlue,
                  background: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  title: t(language, 'Calm minutes', 'සන්සුන් මිනිත්තු'),
                  value: '$calmMinutes',
                  subtitle: t(
                    language,
                    'breathing and grounding',
                    'හුස්ම සහ සන්සුන් කරගැනීම',
                  ),
                  icon: Icons.spa_rounded,
                  iconColor: const Color(0xFF27AE60),
                  background: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetricCard(
                  title: t(language, 'Sessions', 'සැසි'),
                  value: '$completedSessions',
                  subtitle: t(
                    language,
                    'completed exercises',
                    'අවසන් කළ ව්‍යායාම',
                  ),
                  icon: Icons.self_improvement_rounded,
                  iconColor: kSoftTeal,
                  background: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF9F7),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(language, 'Mood journey', 'මනෝභාව ගමන'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  '${t(language, 'Most frequent feeling', 'වැඩිපුරම තිබුණු හැඟීම')}: ${moodEmoji(mostFrequent)} ${moodLabel(language, mostFrequent)}',
                ),
                const SizedBox(height: 12),
                Text(
                  t(
                    language,
                    'Your progress here is not about perfection. It is about noticing, checking in, and choosing care repeatedly.',
                    'මෙහි ප්‍රගතිය පරිපූර්ණත්වය ගැන නොවේ. එය ඔබ ගැන සැලකිලිමත් වෙමින් නැවත නැවත හඳුනාගෙන සහාය තෝරාගැනීම ගැනයි.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String t(AppLanguage language, String english, String sinhala) {
  return language == AppLanguage.sinhala ? sinhala : english;
}

String moodEmoji(MoodType mood) {
  switch (mood) {
    case MoodType.joyful:
      return '😊';
    case MoodType.calm:
      return '😌';
    case MoodType.anxious:
      return '😟';
    case MoodType.sad:
      return '😔';
    case MoodType.angry:
      return '😠';
  }
}

Color moodColor(MoodType mood) {
  switch (mood) {
    case MoodType.joyful:
      return const Color(0xFFF2C94C);
    case MoodType.calm:
      return const Color(0xFF2ECC71);
    case MoodType.anxious:
      return const Color(0xFF5DADE2);
    case MoodType.sad:
      return const Color(0xFF7F8C8D);
    case MoodType.angry:
      return const Color(0xFFE74C3C);
  }
}

String moodLabel(AppLanguage language, MoodType mood) {
  switch (mood) {
    case MoodType.joyful:
      return t(language, 'Hopeful', 'සුබවාදී');
    case MoodType.calm:
      return t(language, 'Calm', 'සන්සුන්');
    case MoodType.anxious:
      return t(language, 'Anxious', 'කනස්සල්ලෙන්');
    case MoodType.sad:
      return t(language, 'Sad', 'දුක්ව');
    case MoodType.angry:
      return t(language, 'Angry', 'කෝපයෙන්');
  }
}

MoodType detectMood(String message) {
  final lower = message.toLowerCase();

  if (_containsAny(lower, [
    'happy',
    'hopeful',
    'good',
    'grateful',
    'excited',
    'හොඳ',
    'සතුටු',
  ])) {
    return MoodType.joyful;
  }
  if (_containsAny(lower, [
    'anxious',
    'panic',
    'worried',
    'afraid',
    'overwhelmed',
    'කනස්සල්ල',
    'බය',
  ])) {
    return MoodType.anxious;
  }
  if (_containsAny(lower, [
    'sad',
    'cry',
    'lonely',
    'tired',
    'down',
    'දුක',
    'තනියම',
  ])) {
    return MoodType.sad;
  }
  if (_containsAny(lower, [
    'angry',
    'mad',
    'frustrated',
    'irritated',
    'කෝප',
    'ඇලුම්',
  ])) {
    return MoodType.angry;
  }
  return MoodType.calm;
}

bool isHighRisk(String message) {
  final lower = message.toLowerCase();
  return _containsAny(lower, [
    'not safe',
    'hurt myself',
    'kill myself',
    'suicide',
    'self harm',
    'want to die',
    'මට ආරක්ෂිත නැහැ',
    'මට මාව තුවාල කරන්න',
  ]);
}

bool _containsAny(String text, List<String> phrases) {
  return phrases.any(text.contains);
}

ChatMessage buildAssistantReply(
  AppLanguage language,
  String message,
  MoodType mood,
) {
  if (isHighRisk(message)) {
    return ChatMessage(
      text: t(
        language,
        'Thank you for telling me. Please move toward a trusted adult or friend right now and contact 1926 or 1333 immediately. While you do that, place some distance between yourself and anything sharp or dangerous, and keep taking slow breaths.',
        'ඔබ මේ ගැන කියපු එකට ස්තූතියි. දැන්ම විශ්වාසවන්ත වැඩිහිටියෙක් හෝ මිතුරෙකු අසළට ගිහින් 1926 හෝ 1333 වහාම අමතන්න. එසේ කරන අතරතුර තුවාල විය හැකි දේවල් වලින් ඈත් වෙලා හෙමින් හුස්ම ගන්න.',
      ),
      isUser: false,
      timestamp: DateTime.now(),
      detectedMood: MoodType.anxious,
    );
  }

  switch (mood) {
    case MoodType.joyful:
      return ChatMessage(
        text: t(
          language,
          'I am glad there is a little light in your day. Hold on to that feeling, and if you want, write down one thing that helped.',
          'ඔබේ දවසේ ටිකක් ආලෝකයක් තියෙනවා කියලා ඇහෙන්න සතුටුයි. එය අල්ලා තබන්න. කැමති නම් එයට උදව් කළ දේවල් එකක් ලියන්න.',
        ),
        isUser: false,
        timestamp: DateTime.now(),
        detectedMood: MoodType.joyful,
      );
    case MoodType.calm:
      return ChatMessage(
        text: t(
          language,
          'You sound steady right now. This could be a good moment for one slow breath in, one slow breath out, and a kind check-in with yourself.',
          'දැන් ඔබ ටිකක් සන්සුන් වගේ. මේ මොහොතේ හෙමින් හුස්මක් ඇතුළට, හෙමින් හුස්මක් පිටට, සහ ඔබ ගැන කරුණාවෙන් check-in එකක් කරන්න හොඳ වෙලාවක්.',
        ),
        isUser: false,
        timestamp: DateTime.now(),
        detectedMood: MoodType.calm,
      );
    case MoodType.anxious:
      return ChatMessage(
        text: t(
          language,
          'That sounds heavy. Let us shrink the moment: place both feet on the floor, unclench your jaw, and breathe in for 4, hold for 4, and breathe out for 4. I can stay with you through the next step.',
          'එය ටිකක් බර වගේ. අපි මේ මොහොත කුඩා කරමු: පාද දෙකම බිමට තබන්න, මුහුණ ලිහිල් කරන්න, 4කට හුස්ම ඇතුළට ගන්න, 4කට තබාගෙන 4කට පිටට දමන්න. ඊළඟ පියවරට මම ඔබත් සමඟ ඉන්නම්.',
        ),
        isUser: false,
        timestamp: DateTime.now(),
        detectedMood: MoodType.anxious,
      );
    case MoodType.sad:
      return ChatMessage(
        text: t(
          language,
          'I am sorry this feels painful right now. You do not need to carry it all at once. Would it help to name one small need: rest, water, a trusted person, or a quiet space?',
          'දැන් මේක වේදනාවක් වගේ දැනෙන එක ගැන කණගාටුයි. මේ සියල්ල එකවර දරාගන්න ඔබට අවශ්‍ය නැහැ. පොඩි අවශ්‍යතාවයක් එකක් කියමුද: විවේකය, වතුර, විශ්වාසවන්ත කෙනෙක්, නැත්නම් නිහඬ අවකාශයක්?',
        ),
        isUser: false,
        timestamp: DateTime.now(),
        detectedMood: MoodType.sad,
      );
    case MoodType.angry:
      return ChatMessage(
        text: t(
          language,
          'It makes sense that strong feelings are showing up. Before reacting, try loosening your shoulders and pressing your feet into the ground for ten seconds. We can turn this intensity into one safe next action.',
          'ශක්තිමත් හැඟීම් එන එක සාමාන්‍යයි. ප්‍රතිචාර දීමට පෙර උරහිස් ලිහිල් කරලා තත්පර 10ක් පාද බිමට තද කරන්න. මේ තීව්‍රතාව ආරක්ෂිත ඊළඟ පියවරක් වෙත හැරවිය හැකියි.',
        ),
        isUser: false,
        timestamp: DateTime.now(),
        detectedMood: MoodType.angry,
      );
  }
}

MoodEntry? moodForDate(List<MoodEntry> entries, DateTime date) {
  for (final entry in entries) {
    if (_isSameDate(entry.date, date)) {
      return entry;
    }
  }
  return null;
}

List<MoodEntry> _replaceMoodForDay(
  List<MoodEntry> entries,
  MoodEntry newEntry,
) {
  final updated = [
    ...entries.where((entry) => !_isSameDate(entry.date, newEntry.date)),
    newEntry,
  ];
  updated.sort((a, b) => b.date.compareTo(a.date));
  return updated;
}

bool _isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

int calculateStreak(List<MoodEntry> entries) {
  if (entries.isEmpty) {
    return 0;
  }

  final uniqueDates =
      entries
          .map(
            (entry) =>
                DateTime(entry.date.year, entry.date.month, entry.date.day),
          )
          .toSet()
          .toList()
        ..sort((a, b) => b.compareTo(a));

  var streak = 0;
  var cursor = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  for (final date in uniqueDates) {
    if (_isSameDate(date, cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    } else if (date.isBefore(cursor)) {
      break;
    }
  }
  return streak;
}

MoodType? mostCommonMood(List<MoodEntry> entries) {
  if (entries.isEmpty) {
    return null;
  }
  final counts = <MoodType, int>{};
  for (final entry in entries) {
    counts.update(entry.mood, (value) => value + 1, ifAbsent: () => 1);
  }
  return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}

String quoteOfTheDay(AppLanguage language) {
  final quotes = [
    t(
      language,
      'You are allowed to rest while healing.',
      'සුවවීම අතරතුර විවේක ගන්න ඔබට අයිතිය තිබේ.',
    ),
    t(
      language,
      'Small calm moments still count as progress.',
      'පොඩි සන්සුන් මොහොතක් වුවත් එය ප්‍රගතියකි.',
    ),
    t(
      language,
      'Your feelings deserve care, not shame.',
      'ඔබේ හැඟීම් ලැජ්ජාව නොව සැලකිල්ලට අර්හයි.',
    ),
    t(
      language,
      'One breath can create a little more space.',
      'එක් හුස්මක් ටිකක් වැඩි ඉඩක් සෑදිය හැකිය.',
    ),
  ];
  final index = (DateTime.now().day + DateTime.now().month) % quotes.length;
  return quotes[index];
}

String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

String formatTimer(int totalSeconds) {
  final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String exerciseTitle(AppLanguage language, ExerciseModel exercise) {
  return t(language, exercise.titleEnglish, exercise.titleSinhala);
}

String exerciseDescription(AppLanguage language, ExerciseModel exercise) {
  return t(language, exercise.descriptionEnglish, exercise.descriptionSinhala);
}

DoctorProfile? doctorById(String? id) {
  if (id == null) {
    return null;
  }
  for (final doctor in kDoctors) {
    if (doctor.id == id) {
      return doctor;
    }
  }
  return null;
}

String doctorName(AppLanguage language, DoctorProfile doctor) {
  return t(language, doctor.nameEnglish, doctor.nameSinhala);
}

String doctorSpecialty(AppLanguage language, DoctorProfile doctor) {
  return t(language, doctor.specialtyEnglish, doctor.specialtySinhala);
}

String doctorApproach(AppLanguage language, DoctorProfile doctor) {
  return t(language, doctor.approachEnglish, doctor.approachSinhala);
}

String doctorAvailability(AppLanguage language, DoctorProfile doctor) {
  return t(language, doctor.availabilityEnglish, doctor.availabilitySinhala);
}

String doctorMode(AppLanguage language, DoctorProfile doctor) {
  return t(language, doctor.modeEnglish, doctor.modeSinhala);
}

String doctorLanguages(AppLanguage language, DoctorProfile doctor) {
  return t(language, doctor.languagesEnglish, doctor.languagesSinhala);
}

String currentPhaseLabel(
  AppLanguage language,
  ExerciseModel exercise,
  int remainingSeconds,
) {
  final cycle = exercise.phases.fold<int>(
    0,
    (sum, phase) => sum + phase.seconds,
  );
  final elapsed = exercise.totalSeconds - remainingSeconds;
  final position = cycle == 0 ? 0 : elapsed % cycle;
  var runningTotal = 0;
  for (final phase in exercise.phases) {
    runningTotal += phase.seconds;
    if (position < runningTotal) {
      return t(language, phase.labelEnglish, phase.labelSinhala);
    }
  }
  return t(
    language,
    exercise.phases.first.labelEnglish,
    exercise.phases.first.labelSinhala,
  );
}

List<MoodEntry> _seedMoodEntries() {
  final today = DateTime.now();
  final moods = [
    MoodType.calm,
    MoodType.anxious,
    MoodType.calm,
    MoodType.sad,
    MoodType.joyful,
    MoodType.calm,
    MoodType.anxious,
  ];

  return List.generate(
    moods.length,
    (index) => MoodEntry(
      date: today.subtract(Duration(days: index)),
      mood: moods[index],
    ),
  );
}

const List<ExerciseModel> kExercises = [
  ExerciseModel(
    titleEnglish: 'Box breathing',
    titleSinhala: 'චතුරස්‍ර හුස්ම',
    descriptionEnglish: 'A steady 4-4-4-4 rhythm to slow the nervous system.',
    descriptionSinhala: '4-4-4-4 රිද්මයකින් ශරීරය සහ මනස සන්සුන් කරන්න.',
    totalSeconds: 48,
    icon: Icons.crop_square_rounded,
    phases: [
      ExercisePhase(
        labelEnglish: 'Inhale',
        labelSinhala: 'ඇතුළට හුස්ම',
        seconds: 4,
      ),
      ExercisePhase(labelEnglish: 'Hold', labelSinhala: 'තබාගන්න', seconds: 4),
      ExercisePhase(
        labelEnglish: 'Exhale',
        labelSinhala: 'පිටට හුස්ම',
        seconds: 4,
      ),
      ExercisePhase(labelEnglish: 'Pause', labelSinhala: 'විවේකය', seconds: 4),
    ],
  ),
  ExerciseModel(
    titleEnglish: '4-7-8 breathing',
    titleSinhala: '4-7-8 හුස්ම',
    descriptionEnglish: 'Helps quiet racing thoughts before rest.',
    descriptionSinhala: 'වේගයෙන් දුවන සිතුවිලි සන්සුන් කර විවේකයට උදව් කරයි.',
    totalSeconds: 57,
    icon: Icons.air_rounded,
    phases: [
      ExercisePhase(
        labelEnglish: 'Inhale',
        labelSinhala: 'ඇතුළට හුස්ම',
        seconds: 4,
      ),
      ExercisePhase(labelEnglish: 'Hold', labelSinhala: 'තබාගන්න', seconds: 7),
      ExercisePhase(
        labelEnglish: 'Exhale',
        labelSinhala: 'පිටට හුස්ම',
        seconds: 8,
      ),
    ],
  ),
  ExerciseModel(
    titleEnglish: 'Grounding reset',
    titleSinhala: 'සන්සුන්කරණ නැවත පිහිටුවීම',
    descriptionEnglish: 'Slow breathing with a short pause to settle the body.',
    descriptionSinhala: 'ශරීරය සන්සුන් කිරීමට හෙමින් හුස්ම හා කෙටි විරාමයක්.',
    totalSeconds: 60,
    icon: Icons.spa_rounded,
    phases: [
      ExercisePhase(
        labelEnglish: 'Inhale',
        labelSinhala: 'ඇතුළට හුස්ම',
        seconds: 5,
      ),
      ExercisePhase(
        labelEnglish: 'Exhale',
        labelSinhala: 'පිටට හුස්ම',
        seconds: 5,
      ),
    ],
  ),
];

const List<DoctorProfile> kDoctors = [
  DoctorProfile(
    id: 'nirmala',
    nameEnglish: 'Dr. Nirmala Perera',
    nameSinhala: 'වෛද්‍ය නිර්මලා පෙරේරා',
    specialtyEnglish: 'Child and adolescent counselor',
    specialtySinhala: 'ළමා සහ යෞවන උපදේශකවරිය',
    approachEnglish:
        'Gentle online counseling for stress, fear, and post-disaster anxiety.',
    approachSinhala:
        'ආපදා අනතුරුපසුව ඇතිවන බිය, ආතතිය, සහ කනස්සල්ල සඳහා මෘදු මාර්ගගත උපදේශනය.',
    availabilityEnglish: 'Today at 5:30 PM',
    availabilitySinhala: 'අද සවස 5:30 ට',
    modeEnglish: 'Video or audio',
    modeSinhala: 'වීඩියෝ හෝ හඬ ඇමතුම',
    languagesEnglish: 'English, Sinhala',
    languagesSinhala: 'ඉංග්‍රීසි, සිංහල',
    isAvailableToday: true,
  ),
  DoctorProfile(
    id: 'sameera',
    nameEnglish: 'Dr. Sameera Fernando',
    nameSinhala: 'වෛද්‍ය සමීර ප්‍රනාන්දු',
    specialtyEnglish: 'Trauma-informed psychologist',
    specialtySinhala: 'ආඝාතය පිළිබඳ පුහුණු මනෝවිද්‍යාඥයා',
    approachEnglish:
        'Supports youth with grounding, sleep difficulty, and emotional recovery.',
    approachSinhala:
        'තරුණයන්ට සන්සුන් කිරීමේ ක්‍රම, නින්දේ අපහසුතා, සහ හැඟීම් යථා තත්ත්වයට ගෙන ඒම සඳහා සහාය දේ.',
    availabilityEnglish: 'Today at 7:00 PM',
    availabilitySinhala: 'අද රාත්‍රී 7:00 ට',
    modeEnglish: 'Video session',
    modeSinhala: 'වීඩියෝ සැසිය',
    languagesEnglish: 'Sinhala, English',
    languagesSinhala: 'සිංහල, ඉංග්‍රීසි',
    isAvailableToday: true,
  ),
  DoctorProfile(
    id: 'kavindi',
    nameEnglish: 'Counselor Kavindi Silva',
    nameSinhala: 'උපදේශිකා කාවින්දි සිල්වා',
    specialtyEnglish: 'School mental health support',
    specialtySinhala: 'පාසල් මානසික සෞඛ්‍ය සහාය',
    approachEnglish:
        'Focused on exam stress, family distress, and confidence rebuilding.',
    approachSinhala:
        'විභාග ආතතිය, පවුල් ගැටලු, සහ විශ්වාසය නැවත ගොඩනැගීම කෙරෙහි අවධානය යොමු කරයි.',
    availabilityEnglish: 'Tomorrow at 4:00 PM',
    availabilitySinhala: 'හෙට සවස 4:00 ට',
    modeEnglish: 'Chat and audio',
    modeSinhala: 'කතාබස් සහ හඬ ඇමතුම',
    languagesEnglish: 'Sinhala',
    languagesSinhala: 'සිංහල',
    isAvailableToday: false,
  ),
];
